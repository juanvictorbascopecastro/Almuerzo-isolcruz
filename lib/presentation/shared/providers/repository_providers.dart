import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/interfaces/auth_repository.dart';
import '../../../data/interfaces/user_repository.dart';
import '../../../data/interfaces/meal_repository.dart';
import '../../../data/interfaces/order_repository.dart';
import '../../../infrastructure/repositories_impl/auth_repository_impl.dart';
import '../../../infrastructure/repositories_impl/user_repository_impl.dart';
import '../../../infrastructure/repositories_impl/meal_repository_impl.dart';
import '../../../infrastructure/repositories_impl/order_repository_impl.dart';
import '../../../data/interfaces/payment_repository.dart';
import '../../../infrastructure/repositories_impl/payment_repository_impl.dart';

// Providers para cada repositorio
//
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  return AuthRepositoryImpl();
});
// Usuario
final userRepositoryProvider = Provider<IUserRepository>((ref) {
  return UserRepositoryImpl();
});
// Menu
final mealRepositoryProvider = Provider<IMealRepository>((ref) {
  return MealRepositoryImpl();
});
// Pedidos
final orderRepositoryProvider = Provider<IOrderRepository>((ref) {
  return OrderRepositoryImpl();
});
// Pagos
final paymentRepositoryProvider = Provider<IPaymentRepository>((ref) {
  return PaymentRepositoryImpl();
});
