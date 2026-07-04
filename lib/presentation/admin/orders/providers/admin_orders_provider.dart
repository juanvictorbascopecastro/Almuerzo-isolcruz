import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../data/models/order_model.dart';
import '../../../../data/models/user_model.dart';
import '../../../shared/providers/repository_providers.dart';

enum OrderFilter { today, week, month }

final orderFilterProvider = StateProvider<OrderFilter>(
  (ref) => OrderFilter.today,
);

final adminOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final filter = ref.watch(orderFilterProvider);
  final repo = ref.watch(orderRepositoryProvider);

  // En un caso real se paginaría o filtraría en Firebase. Por simplicidad de la muestra, cargamos todo y filtramos local.
  // Podrías usar métodos específicos del repositorio como streamAllOrders().
  final allOrdersStream = repo.streamAllOrders();
  final allOrders = await allOrdersStream
      .first; // Tomar la primera emisión para FutureProvider

  final now = DateTime.now();
  return allOrders.where((order) {
    switch (filter) {
      case OrderFilter.today:
        return order.date.year == now.year &&
            order.date.month == now.month &&
            order.date.day == now.day;
      case OrderFilter.week:
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return order.date.isAfter(startOfWeek) ||
            (order.date.year == startOfWeek.year &&
                order.date.day == startOfWeek.day);
      case OrderFilter.month:
        return order.date.year == now.year && order.date.month == now.month;
    }
  }).toList();
});

// Helper provider to fetch user names
final userMapProvider = FutureProvider<Map<String, UserModel>>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  final users = await repo.getAllUsers();
  return {for (var u in users) u.uid: u};
});
