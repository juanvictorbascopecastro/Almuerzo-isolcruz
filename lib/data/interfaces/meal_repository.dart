import '../models/meal_model.dart';
import '../models/daily_menu_model.dart';

abstract class IMealRepository {
  // Meals (Platos)
  Stream<List<MealModel>> streamAllMeals();
  Future<void> createMeal(MealModel meal);
  Future<void> updateMeal(MealModel meal);
  Future<void> deleteMeal(String id);

  // Daily Menu
  Stream<DailyMenuModel?> streamMenuByDate(DateTime date);
  Future<void> setDailyMenu(DailyMenuModel menu);
}
