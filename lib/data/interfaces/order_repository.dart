import '../models/order_model.dart';
import '../models/payment_model.dart';

abstract class IOrderRepository {
  // Orders
  Stream<List<OrderModel>> streamOrdersByUser(String userId);
  Stream<List<OrderModel>> streamAllOrders();
  Future<List<OrderModel>> getUnpaidOrders(); // For optimized dashboard loading

  Stream<List<OrderModel>> streamOrdersByDate(DateTime start, DateTime end);
  Stream<List<OrderModel>> streamOrdersByUserAndDate(
      String userId, DateTime start, DateTime end);

  Future<void> createOrder(OrderModel order);
  Future<void> createMultipleOrders(
    List<OrderModel> orders,
  ); // Bulk order creation by admin
  Future<void> updateOrder(OrderModel order);
}
