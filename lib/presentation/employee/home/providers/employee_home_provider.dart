import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../data/models/meal_model.dart';
import '../../../../data/models/order_model.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../../data/models/daily_menu_model.dart';

final todayDailyMenuProvider = StreamProvider<DailyMenuModel?>((ref) {
  final mealRepo = ref.watch(mealRepositoryProvider);
  return mealRepo.streamMenuByDate(DateTime.now());
});

final todayMenuProvider = StreamProvider<List<MealModel>>((ref) async* {
  final mealRepo = ref.watch(mealRepositoryProvider);
  final dailyMenu = await ref.watch(todayDailyMenuProvider.future);

  if (dailyMenu == null || dailyMenu.availableMealIds.isEmpty) {
    yield [];
    return;
  }

  final allMealsStream = mealRepo.streamAllMeals();
  await for (final allMeals in allMealsStream) {
    final availableMeals = allMeals
        .where((m) => dailyMenu.availableMealIds.contains(m.id))
        .toList();
    yield availableMeals;
    break; // Yield once per menu update
  }
});

final todayUserOrderProvider = StreamProvider<OrderModel?>((ref) async* {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) {
    yield null;
    return;
  }

  final orderRepo = ref.watch(orderRepositoryProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

  final stream = orderRepo.streamOrdersByUserAndDate(user.uid, startOfDay, endOfDay);
  await for (final orders in stream) {
    if (orders.isNotEmpty) {
      yield orders.first;
    } else {
      yield null;
    }
  }
});

class OrderSelectionState {
  final List<MealModel> selectedMeals;
  final double totalPrice;

  OrderSelectionState({this.selectedMeals = const [], this.totalPrice = 0.0});

  OrderSelectionState copyWith({
    List<MealModel>? selectedMeals,
    double? totalPrice,
  }) {
    return OrderSelectionState(
      selectedMeals: selectedMeals ?? this.selectedMeals,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}

final orderSelectionProvider =
    StateNotifierProvider<OrderSelectionNotifier, OrderSelectionState>((ref) {
      return OrderSelectionNotifier();
    });

class OrderSelectionNotifier extends StateNotifier<OrderSelectionState> {
  OrderSelectionNotifier() : super(OrderSelectionState());

  void toggleMeal(MealModel meal) {
    final currentList = List<MealModel>.from(state.selectedMeals);
    if (currentList.any((m) => m.id == meal.id)) {
      currentList.removeWhere((m) => m.id == meal.id);
    } else {
      currentList.add(meal);
    }
    _recalculatePrice(currentList);
  }

  void _recalculatePrice(List<MealModel> meals) {
    double total = 0.0;
    
    // Buscar si hay un Segundo seleccionado
    MealModel? mainMeal;
    try {
      mainMeal = meals.firstWhere(
        (m) => m.category.toLowerCase() == 'segundo' || m.category.toLowerCase() == 'plato',
      );
    } catch (_) {
      mainMeal = null; // No hay segundo
    }

    for (var meal in meals) {
      if (meal.category.toLowerCase() == 'sopa') {
        // Si hay Segundo, la sopa cuesta el sopaExtraPrice configurado en el Segundo.
        // Si NO hay Segundo, la sopa cuesta su basePrice normal a la carta.
        total += mainMeal != null ? mainMeal.sopaExtraPrice : meal.basePrice;
      } else if (meal.category.toLowerCase() == 'refresco') {
        // Similar para el refresco
        total += mainMeal != null ? mainMeal.refrescoExtraPrice : meal.basePrice;
      } else {
        // Segundos, Postres, u otros se cobran a su precio base
        total += meal.basePrice;
      }
    }

    state = state.copyWith(selectedMeals: meals, totalPrice: total);
  }

  void setMeals(List<MealModel> meals) {
    _recalculatePrice(meals);
  }

  void clear() {
    state = OrderSelectionState();
  }
}

final submitOrderProvider = FutureProvider.family<void, OrderSelectionState>((
  ref,
  orderState,
) async {
  final dailyMenu = await ref.read(todayDailyMenuProvider.future);
  
  if (dailyMenu != null) {
    DateTime? deadline = dailyMenu.deadline;
    if (deadline == null) {
      deadline = DateTime(
        dailyMenu.date.year,
        dailyMenu.date.month,
        dailyMenu.date.day,
        11, // 11:00 AM fallback
        0,
      );
    }
    
    if (DateTime.now().isAfter(deadline)) {
      throw Exception('El tiempo límite para solicitar o editar almuerzo ha expirado.');
    }
  }

  final orderRepo = ref.watch(orderRepositoryProvider);
  final user = await ref.read(currentUserProvider.future);

  if (user == null) throw Exception('Usuario no autenticado');
  if (orderState.selectedMeals.isEmpty)
    throw Exception('No has seleccionado ningún plato');

  final existingOrder = await ref.read(todayUserOrderProvider.future);

  final selectedMealsData = orderState.selectedMeals
        .map(
          (m) {
            MealModel? mainMeal;
            try {
              mainMeal = orderState.selectedMeals.firstWhere(
                (sm) => sm.category.toLowerCase() == 'segundo' || sm.category.toLowerCase() == 'plato',
              );
            } catch (_) {}

            double appliedPrice = m.basePrice;
            if (m.category.toLowerCase() == 'sopa' && mainMeal != null) {
              appliedPrice = mainMeal.sopaExtraPrice;
            } else if (m.category.toLowerCase() == 'refresco' && mainMeal != null) {
              appliedPrice = mainMeal.refrescoExtraPrice;
            }

            return {
              'id': m.id,
              'name': m.name,
              'category': m.category,
              'price_applied': appliedPrice,
            };
          }
        )
        .toList();

  if (existingOrder != null) {
    // Update existing order
    final updatedOrder = existingOrder.copyWith(
      selectedMeals: selectedMealsData,
      totalPrice: orderState.totalPrice,
      updatedAt: DateTime.now(),
    );
    await orderRepo.updateOrder(updatedOrder);

    // Update user debt difference
    final userRepo = ref.watch(userRepositoryProvider);
    final difference = orderState.totalPrice - existingOrder.totalPrice;
    if (difference != 0) {
      await userRepo.updateUserDebt(
        user.uid,
        user.totalDebt + difference,
      );
    }
  } else {
    // Create new order
    final newOrder = OrderModel(
      id: '', // Generated by repo
      userId: user.uid,
      date: DateTime.now(),
      selectedMeals: selectedMealsData,
      totalPrice: orderState.totalPrice,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await orderRepo.createOrder(newOrder);

    // Also update user's total debt
    final userRepo = ref.watch(userRepositoryProvider);
    await userRepo.updateUserDebt(
      user.uid,
      user.totalDebt + orderState.totalPrice,
    );
  }
});
