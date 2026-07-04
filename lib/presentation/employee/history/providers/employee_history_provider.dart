import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../data/models/order_model.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../shared/providers/auth_provider.dart';

final selectedDateFilterProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final myOrdersProvider = StreamProvider<List<OrderModel>>((ref) async* {
  final user = await ref.watch(currentUserProvider.future);
  if (user == null) {
    yield [];
    return;
  }

  final selectedDate = ref.watch(selectedDateFilterProvider);
  final startOfDay = DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
  );
  final endOfDay = DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
    23,
    59,
    59,
    999,
  );

  final orderRepo = ref.watch(orderRepositoryProvider);
  yield* orderRepo.streamOrdersByUserAndDate(user.uid, startOfDay, endOfDay);
});
