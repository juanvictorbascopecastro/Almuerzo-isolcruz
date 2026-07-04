import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/models/order_model.dart';
import '../../../shared/providers/repository_providers.dart';

class DashboardData {
  final int totalEmployees;
  final double totalPendingDebt;
  final int totalOrdersToday;
  final List<UserDebtInfo> userDebts;

  DashboardData({
    required this.totalEmployees,
    required this.totalPendingDebt,
    required this.totalOrdersToday,
    required this.userDebts,
  });
}

class UserDebtInfo {
  final UserModel user;
  final double calculatedDebt;
  final List<OrderModel> pendingOrders;

  UserDebtInfo({
    required this.user,
    required this.calculatedDebt,
    required this.pendingOrders,
  });
}

final adminDashboardProvider = FutureProvider<DashboardData>((ref) async {
  final userRepo = ref.watch(userRepositoryProvider);
  final orderRepo = ref.watch(orderRepositoryProvider);

  // Optimización: 2 consultas en paralelo
  final results = await Future.wait([
    userRepo.getAllUsers(),
    orderRepo.getUnpaidOrders(),
  ]);

  final users = results[0] as List<UserModel>;
  final unpaidOrders = results[1] as List<OrderModel>;

  final employees = users
      .where((u) => !u.email.contains('admin'))
      .toList(); // O filtra por role si está definido

  double totalDebt = 0.0;
  int ordersToday = 0;
  final now = DateTime.now();

  final List<UserDebtInfo> userDebtsList = [];

  for (var employee in employees) {
    final employeeOrders = unpaidOrders
        .where((o) => o.userId == employee.uid)
        .toList();

    // Count today's orders
    final todayOrders = unpaidOrders
        .where(
          (o) =>
              o.userId == employee.uid &&
              o.date.year == now.year &&
              o.date.month == now.month &&
              o.date.day == now.day,
        )
        .toList();
    ordersToday += todayOrders.length;

    double debt = 0.0;
    for (var o in employeeOrders) {
      debt += o.totalPrice;
    }

    totalDebt += debt;

    if (debt > 0) {
      userDebtsList.add(
        UserDebtInfo(
          user: employee,
          calculatedDebt: debt,
          pendingOrders: employeeOrders,
        ),
      );
    }
  }

  // Ordenar por mayor deuda
  userDebtsList.sort((a, b) => b.calculatedDebt.compareTo(a.calculatedDebt));

  return DashboardData(
    totalEmployees: employees.length,
    totalPendingDebt: totalDebt,
    totalOrdersToday: ordersToday,
    userDebts: userDebtsList,
  );
});
