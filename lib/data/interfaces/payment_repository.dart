import '../models/order_model.dart';
import '../models/payment_model.dart';

abstract class IPaymentRepository {
  Future<void> registerPayment(
    PaymentModel payment,
    List<OrderModel> ordersToMarkAsPaid,
  );
  
  Future<void> cancelPayment(PaymentModel payment);
  
  Future<List<PaymentModel>> getPaymentsByUser(String userId);
  
  Future<List<PaymentModel>> getUserPaymentsSince(String userId, DateTime fromDate);
  
  Future<List<PaymentModel>> getAllPaymentsSince(DateTime fromDate);
  
  Stream<List<PaymentModel>> streamAllPayments(DateTime fromDate);
}
