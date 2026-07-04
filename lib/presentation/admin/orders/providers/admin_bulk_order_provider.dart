import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../data/models/meal_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/models/order_model.dart';
import '../../../shared/providers/repository_providers.dart';

final bulkOrderDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final adminTodayMenuProvider = FutureProvider<List<MealModel>>((ref) async {
  final date = ref.watch(bulkOrderDateProvider);
  final mealRepo = ref.watch(mealRepositoryProvider);

  final menuStream = mealRepo.streamMenuByDate(date);
  final menu = await menuStream.first;

  if (menu == null || menu.availableMealIds.isEmpty) return [];

  final allMeals = await mealRepo.streamAllMeals().first;
  return allMeals.where((m) => menu.availableMealIds.contains(m.id)).toList();
});

class BulkOrderState {
  // Map of userId -> selected meals
  final Map<String, List<MealModel>> selectedOrders;
  // Map of userId -> OrderModel (for tracking existing orders, times, etc.)
  final Map<String, OrderModel> existingOrders;
  final bool isSubmitting;
  final bool isLoading;

  BulkOrderState({
    this.selectedOrders = const {},
    this.existingOrders = const {},
    this.isSubmitting = false,
    this.isLoading = false,
  });

  BulkOrderState copyWith({
    Map<String, List<MealModel>>? selectedOrders,
    Map<String, OrderModel>? existingOrders,
    bool? isSubmitting,
    bool? isLoading,
  }) {
    return BulkOrderState(
      selectedOrders: selectedOrders ?? this.selectedOrders,
      existingOrders: existingOrders ?? this.existingOrders,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final bulkOrderProvider =
    StateNotifierProvider<BulkOrderNotifier, BulkOrderState>((ref) {
      return BulkOrderNotifier(ref);
    });

class BulkOrderNotifier extends StateNotifier<BulkOrderState> {
  final Ref ref;
  BulkOrderNotifier(this.ref) : super(BulkOrderState()) {
    _loadExistingOrders();
  }

  Future<void> _loadExistingOrders() async {
    state = state.copyWith(isLoading: true);
    final date = ref.read(bulkOrderDateProvider);
    final orderRepo = ref.read(orderRepositoryProvider);
    final mealRepo = ref.read(mealRepositoryProvider);

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

    final stream = orderRepo.streamOrdersByDate(startOfDay, endOfDay);
    
    // We only need the first snapshot for the initial load
    final orders = await stream.first;
    final allMeals = await mealRepo.streamAllMeals().first;

    final Map<String, List<MealModel>> newSelected = {};
    final Map<String, OrderModel> newExisting = {};

    for (final order in orders) {
      newExisting[order.userId] = order;
      final mealIds = order.selectedMeals.map((m) => m['id'] as String).toList();
      final userMeals = allMeals.where((m) => mealIds.contains(m.id)).toList();
      newSelected[order.userId] = userMeals;
    }

    if (mounted) {
      state = state.copyWith(
        selectedOrders: newSelected,
        existingOrders: newExisting,
        isLoading: false,
      );
    }
  }

  void setMealsForUser(String userId, List<MealModel> meals) {
    final updated = Map<String, List<MealModel>>.from(state.selectedOrders);
    if (meals.isEmpty) {
      updated.remove(userId);
    } else {
      updated[userId] = meals;
    }
    state = state.copyWith(selectedOrders: updated);
  }

  double calculatePriceForMeals(List<MealModel> meals) {
    double total = 0.0;
    MealModel? mainMeal;
    try {
      mainMeal = meals.firstWhere(
        (m) => m.category.toLowerCase() == 'segundo' || m.category.toLowerCase() == 'plato',
      );
    } catch (_) {
      mainMeal = null;
    }

    for (var meal in meals) {
      if (meal.category.toLowerCase() == 'sopa') {
        total += mainMeal != null ? mainMeal.sopaExtraPrice : meal.basePrice;
      } else if (meal.category.toLowerCase() == 'refresco') {
        total += mainMeal != null ? mainMeal.refrescoExtraPrice : meal.basePrice;
      } else {
        total += meal.basePrice;
      }
    }
    return total;
  }

  Future<void> submitBulkOrders(List<UserModel> usersList) async {
    state = state.copyWith(isSubmitting: true);
    try {
      final orderRepo = ref.read(orderRepositoryProvider);
      final userRepo = ref.read(userRepositoryProvider);

      for (final entry in state.selectedOrders.entries) {
        final userId = entry.key;
        final meals = entry.value;
        final price = calculatePriceForMeals(meals);
        final existingOrder = state.existingOrders[userId];

        // Format selected meals for Firebase
        final selectedMealsData = meals.map(
          (m) {
            MealModel? mainMeal;
            try {
              mainMeal = meals.firstWhere(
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
        ).toList();

        if (existingOrder != null) {
          // Update existing order
          final updatedOrder = existingOrder.copyWith(
            selectedMeals: selectedMealsData,
            totalPrice: price,
            updatedAt: DateTime.now(),
          );
          await orderRepo.updateOrder(updatedOrder);

          // Update user debt difference
          final difference = price - existingOrder.totalPrice;
          if (difference != 0) {
            final user = usersList.firstWhere((u) => u.uid == userId);
            await userRepo.updateUserDebt(userId, user.totalDebt + difference);
          }
        } else {
          // Create new order
          final newOrder = OrderModel(
            id: '',
            userId: userId,
            date: ref.read(bulkOrderDateProvider),
            selectedMeals: selectedMealsData,
            totalPrice: price,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await orderRepo.createOrder(newOrder);

          // Find user to update debt
          final user = usersList.firstWhere((u) => u.uid == userId);
          await userRepo.updateUserDebt(userId, user.totalDebt + price);
        }
      }

      // Reload orders to reflect changes properly
      await _loadExistingOrders();
    } finally {
      if (mounted) state = state.copyWith(isSubmitting: false);
    }
  }
}
