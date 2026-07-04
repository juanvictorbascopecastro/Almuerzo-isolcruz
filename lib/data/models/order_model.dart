import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id; // id del pedido
  final String userId; // id del usuario
  final DateTime date; // fecha del pedido
  final List<Map<String, dynamic>>
  selectedMeals; // id, name, category, price_applied
  final double totalPrice; // precio total del pedido
  final String status; // 'pending_payment', 'paid'
  final String? idPayment; // id del pago
  final DateTime createdAt; // fecha de creación
  final DateTime updatedAt; // fecha de actualización

  OrderModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.selectedMeals,
    required this.totalPrice,
    this.status = 'pending_payment',
    this.idPayment,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'date': Timestamp.fromDate(date),
      'selected_meals': selectedMeals,
      'total_price': totalPrice,
      'status': status,
      'idPayment': idPayment,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['user_id'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      selectedMeals: List<Map<String, dynamic>>.from(
        map['selected_meals'] ?? [],
      ),
      totalPrice: (map['total_price'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending_payment',
      idPayment: map['idPayment'],
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    DateTime? date,
    List<Map<String, dynamic>>? selectedMeals,
    double? totalPrice,
    String? status,
    String? idPayment,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      selectedMeals: selectedMeals ?? this.selectedMeals,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      idPayment: idPayment ?? this.idPayment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
