import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../data/models/daily_menu_model.dart';
import '../../../shared/providers/repository_providers.dart';
import 'package:intl/intl.dart';

// Provider para la fecha seleccionada
final selectedMenuDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// Provider para el menú del día seleccionado
final menuByDateProvider = StreamProvider.family<DailyMenuModel?, DateTime>((
  ref,
  date,
) {
  return ref.watch(mealRepositoryProvider).streamMenuByDate(date);
});

// State para los checkboxes
class MenuSelectionState {
  final Set<String> selectedMealIds;
  final bool isLoading;

  MenuSelectionState({this.selectedMealIds = const {}, this.isLoading = false});

  MenuSelectionState copyWith({Set<String>? selectedMealIds, bool? isLoading}) {
    return MenuSelectionState(
      selectedMealIds: selectedMealIds ?? this.selectedMealIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

final menuSelectionNotifierProvider =
    StateNotifierProvider.family<
      MenuSelectionNotifier,
      MenuSelectionState,
      DateTime
    >((ref, date) {
      return MenuSelectionNotifier(ref, date);
    });

//Notifier
class MenuSelectionNotifier extends StateNotifier<MenuSelectionState> {
  final Ref ref;
  final DateTime date;

  MenuSelectionNotifier(this.ref, this.date) : super(MenuSelectionState()) {
    _loadExistingMenu();
  }

  // Carga del menú existente
  void _loadExistingMenu() {
    final stream = ref.read(mealRepositoryProvider).streamMenuByDate(date);
    stream.listen((menu) {
      if (menu != null && mounted) {
        state = state.copyWith(selectedMealIds: menu.availableMealIds.toSet());
      } else if (mounted) {
        state = state.copyWith(selectedMealIds: {});
      }
    });
  }

  // Cambiar estado del checkbox
  void toggleMeal(String mealId) {
    final updated = Set<String>.from(state.selectedMealIds);
    if (updated.contains(mealId)) {
      updated.remove(mealId);
    } else {
      updated.add(mealId);
    }
    state = state.copyWith(selectedMealIds: updated);
  }

  // Guardar menú
  Future<void> saveMenu(DateTime deadline) async {
    state = state.copyWith(isLoading: true);
    try {
      final repo = ref.read(mealRepositoryProvider);
      final newMenu = DailyMenuModel(
        id: DateFormat('yyyy-MM-dd').format(date),
        date: date,
        availableMealIds: state.selectedMealIds.toList(),
        deadline: deadline,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await repo.setDailyMenu(newMenu);
    } finally {
      if (mounted) state = state.copyWith(isLoading: false);
    }
  }
}
