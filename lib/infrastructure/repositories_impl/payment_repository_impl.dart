import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/constants/firebase_collections.dart';
import '../../config/env.dart';
import '../../data/interfaces/payment_repository.dart';
import '../../data/models/order_model.dart';
import '../../data/models/payment_model.dart';

class PaymentRepositoryImpl implements IPaymentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _ordersRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.orders);

  CollectionReference get _paymentsRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.payments);

  CollectionReference get _usersRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.users);

  @override
  Future<void> registerPayment(
    PaymentModel payment,
    List<OrderModel> ordersToMarkAsPaid,
  ) async {
    try {
      final batch = _firestore.batch();

      // 1. Create Payment record
      final paymentRef = _paymentsRef.doc();
      final newPayment = PaymentModel(
        id: paymentRef.id,
        userId: payment.userId,
        amount: payment.amount,
        relatedOrderIds: ordersToMarkAsPaid.map((e) => e.id).toList(),
        adminId: payment.adminId,
        date: payment.date,
        createdAt: DateTime.now(),
      );
      batch.set(paymentRef, newPayment.toMap());

      // 2. Update all corresponding orders with idPayment
      for (var order in ordersToMarkAsPaid) {
        final orderRef = _ordersRef.doc(order.id);
        batch.update(orderRef, {
          'idPayment': paymentRef.id,
          'status': 'paid',
          'updated_at': FieldValue.serverTimestamp(),
        });
      }

      // 3. Update User's total debt (atomically)
      final userRef = _usersRef.doc(payment.userId);
      batch.update(userRef, {
        'total_debt': FieldValue.increment(-payment.amount),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Execute the batch write
      await batch.commit();
    } catch (e) {
      print('Error en registerPayment: $e');
      rethrow;
    }
  }

  @override
  Future<void> cancelPayment(PaymentModel payment) async {
    try {
      final batch = _firestore.batch();

      // 1. Delete Payment record
      final paymentRef = _paymentsRef.doc(payment.id);
      batch.delete(paymentRef);

      // 2. Update corresponding orders to remove idPayment and set pending
      for (var orderId in payment.relatedOrderIds) {
        final orderRef = _ordersRef.doc(orderId);
        batch.update(orderRef, {
          'idPayment': FieldValue.delete(),
          'status': 'pending_payment',
          'updated_at': FieldValue.serverTimestamp(),
        });
      }

      // 3. Revert User's total debt (atomically add the amount back)
      final userRef = _usersRef.doc(payment.userId);
      batch.update(userRef, {
        'total_debt': FieldValue.increment(payment.amount),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Execute the batch write
      await batch.commit();
    } catch (e) {
      print('Error en cancelPayment: $e');
      rethrow;
    }
  }

  @override
  Future<List<PaymentModel>> getPaymentsByUser(String userId) async {
    try {
      final snapshot = await _paymentsRef
          .where('user_id', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();
      return snapshot.docs
          .map(
            (doc) => PaymentModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error en getPaymentsByUser: $e');
      rethrow;
    }
  }

  @override
  Future<List<PaymentModel>> getUserPaymentsSince(String userId, DateTime fromDate) async {
    try {
      final snapshot = await _paymentsRef
          .where('user_id', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(fromDate))
          .orderBy('date', descending: true)
          .get();
      return snapshot.docs
          .map(
            (doc) => PaymentModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error en getUserPaymentsSince: $e');
      rethrow;
    }
  }

  @override
  Future<List<PaymentModel>> getAllPaymentsSince(DateTime fromDate) async {
    try {
      final snapshot = await _paymentsRef
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(fromDate))
          .orderBy('date', descending: true)
          .get();
      return snapshot.docs
          .map(
            (doc) => PaymentModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    } catch (e) {
      print('Error en getAllPaymentsSince: $e');
      rethrow;
    }
  }

  @override
  Stream<List<PaymentModel>> streamAllPayments(DateTime fromDate) {
    return _paymentsRef
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(fromDate))
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => PaymentModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();
    });
  }
}
