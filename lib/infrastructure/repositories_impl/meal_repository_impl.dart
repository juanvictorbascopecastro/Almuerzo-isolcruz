import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/constants/firebase_collections.dart';
import '../../config/env.dart';
import '../../data/interfaces/meal_repository.dart';
import '../../data/models/daily_menu_model.dart';
import '../../data/models/meal_model.dart';

class MealRepositoryImpl implements IMealRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _mealsRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.meals);
  CollectionReference get _menusRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.dailyMenus);

  //
  @override
  Future<void> createMeal(MealModel meal) async {
    final docRef = _mealsRef.doc();
    final newMeal = MealModel(
      id: docRef.id,
      name: meal.name,
      category: meal.category,
      basePrice: meal.basePrice,
      sopaExtraPrice: meal.sopaExtraPrice,
      refrescoExtraPrice: meal.refrescoExtraPrice,
      isActive: meal.isActive,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await docRef.set(newMeal.toMap());
  }

  //
  @override
  Future<void> deleteMeal(String id) async {
    await _mealsRef.doc(id).delete();
  }

  @override
  Stream<List<MealModel>> streamAllMeals() {
    return _mealsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) =>
                MealModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    });
  }

  @override
  Future<void> updateMeal(MealModel meal) async {
    final map = meal.toMap();
    map['updated_at'] = FieldValue.serverTimestamp();
    await _mealsRef.doc(meal.id).update(map);
  }

  @override
  Future<void> setDailyMenu(DailyMenuModel menu) async {
    final startOfDay = DateTime(menu.date.year, menu.date.month, menu.date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    // Trata de buscar si ya existe un menu para esta fecha para actualizarlo
    final existing = await _menusRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      await _menusRef.doc(existing.docs.first.id).update({
        'available_meal_ids': menu.availableMealIds,
        'deadline': menu.deadline != null
            ? Timestamp.fromDate(menu.deadline!)
            : null,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } else {
      final docRef = _menusRef.doc();
      final newMenu = DailyMenuModel(
        id: docRef.id,
        date: startOfDay,
        availableMealIds: menu.availableMealIds,
        deadline: menu.deadline,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await docRef.set(newMenu.toMap());
    }
  }

  //
  @override
  Stream<DailyMenuModel?> streamMenuByDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return _menusRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThan: Timestamp.fromDate(endOfDay))
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            return DailyMenuModel.fromMap(
              snapshot.docs.first.data() as Map<String, dynamic>,
              snapshot.docs.first.id,
            );
          }
          return null;
        });
  }
}
