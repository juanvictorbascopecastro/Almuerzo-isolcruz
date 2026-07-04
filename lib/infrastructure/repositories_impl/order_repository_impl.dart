import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/constants/firebase_collections.dart';
import '../../config/env.dart';
import '../../data/interfaces/order_repository.dart';
import '../../data/models/order_model.dart';

class OrderRepositoryImpl implements IOrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _ordersRef => _firestore
      .collection(Env.collectionBase)
      .doc(Env.rootDocument)
      .collection(FirebaseCollections.orders); // orders
  // // CollectionReference get _paymentsRef => _firestore
  // //     .collection(Env.collectionBase)
  // //     .doc(Env.rootDocument)
  // //     .collection(FirebaseCollections.payments); // payments
  // // CollectionReference get _usersRef => _firestore
  // //     .collection(Env.collectionBase)
  // //     .doc(Env.rootDocument)
  // //     .collection(FirebaseCollections.users); // users

  // TODO: implementar createOrder con bat
  @override
  Future<void> createOrder(OrderModel order) async {
    try {
      final docRef = _ordersRef.doc();
      final newOrder = order.copyWith(
        id: docRef.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await docRef.set(newOrder.toMap());
    } catch (e) {
      print('Error en createOrder: $e');
      rethrow;
    }
  }

  // editar una orden
  @override
  Future<void> updateOrder(OrderModel order) async {
    try {
      final docRef = _ordersRef.doc(order.id);
      final updatedOrder = order.copyWith(updatedAt: DateTime.now());
      await docRef.update(updatedOrder.toMap());
    } catch (e) {
      print('Error en updateOrder: $e');
      rethrow;
    }
  }

  // crear multiples ordenes
  @override
  Future<void> createMultipleOrders(List<OrderModel> orders) async {
    try {
      final batch = _firestore.batch();
      for (var order in orders) {
        final docRef = _ordersRef.doc();
        final newOrder = order.copyWith(
          id: docRef.id,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        batch.set(docRef, newOrder.toMap());
      }
      await batch.commit();
    } catch (e) {
      print('Error en createMultipleOrders: $e');
      rethrow;
    }
  }

  // obtener ordenes no pagadas
  @override
  Future<List<OrderModel>> getUnpaidOrders() async {
    try {
      // Optimization for dashboard: getting unpaid orders.
      final snapshot = await _ordersRef.where('idPayment', isNull: true).get();
      return snapshot.docs
          .map(
            (doc) =>
                OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      print('Error en getUnpaidOrders: $e');
      rethrow;
    }
  }

  @override
  Stream<List<OrderModel>> streamAllOrders() {
    return _ordersRef
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();
        })
        .handleError((e) {
          print('Error en streamAllOrders: $e');
        });
  }

  @override
  Stream<List<OrderModel>> streamOrdersByUser(String userId) {
    return _ordersRef
        .where('user_id', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();
        })
        .handleError((e) {
          print('Error en streamOrdersByUser: $e');
        });
  }

  @override
  Stream<List<OrderModel>> streamOrdersByDate(DateTime start, DateTime end) {
    return _ordersRef
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .orderBy('date', descending: false) // Change to ascending for WhatsApp list
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();
        })
        .handleError((e) {
          print('Error en streamOrdersByDate: $e');
        });
  }

  @override
  Stream<List<OrderModel>> streamOrdersByUserAndDate(
      String userId, DateTime start, DateTime end) {
    return _ordersRef
        .where('user_id', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map(
                (doc) => OrderModel.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();
        })
        .handleError((e) {
          print('Error en streamOrdersByUserAndDate: $e');
        });
  }
}
