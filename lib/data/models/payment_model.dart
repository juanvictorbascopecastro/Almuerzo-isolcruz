import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final String userId;
  final double amount;
  final List<String> relatedOrderIds;
  final String? adminId;
  final DateTime date;
  final DateTime createdAt;

  PaymentModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.relatedOrderIds,
    this.adminId,
    required this.date,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'amount': amount,
      'related_order_ids': relatedOrderIds,
      'admin_id': adminId,
      'date': Timestamp.fromDate(date),
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map, String id) {
    return PaymentModel(
      id: id,
      userId: map['user_id'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      relatedOrderIds: List<String>.from(map['related_order_ids'] ?? []),
      adminId: map['admin_id'],
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
