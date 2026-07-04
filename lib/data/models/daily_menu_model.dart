import 'package:cloud_firestore/cloud_firestore.dart';

class DailyMenuModel {
  final String id;
  final DateTime date; // fecha del menú
  final List<String> availableMealIds; // ids de los almuerzos disponibles
  final DateTime? deadline; // fecha límite para hacer pedidos
  final DateTime createdAt; // fecha de creación
  final DateTime updatedAt; // fecha de actualización

  DailyMenuModel({
    required this.id,
    required this.date,
    required this.availableMealIds,
    this.deadline,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'available_meal_ids': availableMealIds,
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  factory DailyMenuModel.fromMap(Map<String, dynamic> map, String id) {
    return DailyMenuModel(
      id: id,
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      availableMealIds: List<String>.from(map['available_meal_ids'] ?? []),
      deadline: (map['deadline'] as Timestamp?)?.toDate(),
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
