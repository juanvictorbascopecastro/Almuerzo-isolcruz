import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../data/models/user_model.dart';
import '../../../../data/models/order_model.dart';
import '../../../../data/models/payment_model.dart';
import '../../../shared/providers/repository_providers.dart';

enum PaymentFilter {
  today,
  week,
  month,
  threeMonths,
}

final globalPaymentsProvider = FutureProvider.family<List<PaymentModel>, PaymentFilter>((ref, filter) async {
  final repo = ref.watch(paymentRepositoryProvider);
  DateTime fromDate;
  final now = DateTime.now();
  switch (filter) {
    case PaymentFilter.today:
      fromDate = DateTime(now.year, now.month, now.day);
      break;
    case PaymentFilter.week:
      fromDate = now.subtract(const Duration(days: 7));
      break;
    case PaymentFilter.month:
      fromDate = now.subtract(const Duration(days: 30));
      break;
    case PaymentFilter.threeMonths:
      fromDate = now.subtract(const Duration(days: 90));
      break;
  }
  return await repo.getAllPaymentsSince(fromDate);
});

// Provee usuarios con deuda total > 0
final debtorsProvider = FutureProvider<List<UserModel>>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  final users = await repo.getAllUsers();
  return users.where((u) => u.totalDebt > 0).toList();
});

// Provee todos los usuarios
final allUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  return await repo.getAllUsers();
});

// Provee usuarios sin deuda (0 deuda)
final paidUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  final repo = ref.watch(userRepositoryProvider);
  final users = await repo.getAllUsers();
  return users.where((u) => u.totalDebt == 0).toList();
});

// Provee el historial de pagos de un usuario de los últimos 2 meses
final userPaymentHistoryProvider = FutureProvider.family<List<PaymentModel>, String>((ref, userId) async {
  final repo = ref.watch(paymentRepositoryProvider);
  final twoMonthsAgo = DateTime.now().subtract(const Duration(days: 60));
  return await repo.getUserPaymentsSince(userId, twoMonthsAgo);
});

// Provider pendiente ordenado por usuarios espesifico
final userPendingOrdersProvider =
    FutureProvider.family<List<OrderModel>, String>((ref, userId) async {
      final repo = ref.watch(orderRepositoryProvider);
      final stream = repo.streamOrdersByUser(userId);
      final orders = await stream.first;
      return orders
          .where((o) => o.idPayment == null && o.status != 'paid')
          .toList();
    });

class PaymentSelectionState {
  final Set<String> selectedOrderIds;
  final bool isSubmitting;

  PaymentSelectionState({
    this.selectedOrderIds = const {},
    this.isSubmitting = false,
  });

  PaymentSelectionState copyWith({
    Set<String>? selectedOrderIds,
    bool? isSubmitting,
  }) {
    return PaymentSelectionState(
      selectedOrderIds: selectedOrderIds ?? this.selectedOrderIds,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

final paymentSelectionProvider =
    StateNotifierProvider.family<
      PaymentSelectionNotifier,
      PaymentSelectionState,
      String
    >((ref, userId) {
      return PaymentSelectionNotifier(ref, userId);
    });

class PaymentSelectionNotifier extends StateNotifier<PaymentSelectionState> {
  final Ref ref;
  final String userId;

  PaymentSelectionNotifier(this.ref, this.userId)
    : super(PaymentSelectionState());

  // cambia el estado de la orden seleccionada
  void toggleOrder(String orderId) {
    final updated = Set<String>.from(state.selectedOrderIds);
    if (updated.contains(orderId)) {
      updated.remove(orderId);
    } else {
      updated.add(orderId);
    }
    state = state.copyWith(selectedOrderIds: updated);
  }

  void selectAll(List<OrderModel> orders) {
    state = state.copyWith(selectedOrderIds: orders.map((e) => e.id).toSet());
  }

  void deselectAll() {
    state = state.copyWith(selectedOrderIds: {});
  }

  Future<void> submitPayment(
    List<OrderModel> selectedOrders,
    UserModel user,
  ) async {
    state = state.copyWith(isSubmitting: true);
    try {
      final paymentRepo = ref.read(paymentRepositoryProvider);
      
      double amountPaid = 0.0;
      for (final order in selectedOrders) {
        amountPaid += order.totalPrice;
      }

      final currentUser = await ref.read(authRepositoryProvider).getCurrentUser();
      final adminId = currentUser?.uid ?? '';

      final newPayment = PaymentModel(
        id: '', // Será asignado en el repositorio
        userId: user.uid,
        amount: amountPaid,
        relatedOrderIds: selectedOrders.map((e) => e.id).toList(),
        adminId: adminId,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await paymentRepo.registerPayment(newPayment, selectedOrders);

      // actualiza los provider
      ref.invalidate(debtorsProvider);
      ref.invalidate(paidUsersProvider);
      ref.invalidate(allUsersProvider);
      ref.invalidate(userPendingOrdersProvider(user.uid));
      ref.invalidate(userPaymentHistoryProvider(user.uid));
      ref.invalidate(globalPaymentsProvider);
      state = PaymentSelectionState();
    } finally {
      if (mounted) state = state.copyWith(isSubmitting: false);
    }
  }
}

// Provider para anular pagos
final paymentCancellationProvider = StateNotifierProvider<PaymentCancellationNotifier, bool>((ref) {
  return PaymentCancellationNotifier(ref);
});

class PaymentCancellationNotifier extends StateNotifier<bool> {
  final Ref ref;

  PaymentCancellationNotifier(this.ref) : super(false);

  Future<void> cancelPayment(PaymentModel payment) async {
    state = true;
    try {
      final paymentRepo = ref.read(paymentRepositoryProvider);
      await paymentRepo.cancelPayment(payment);

      // Actualizar la interfaz
      ref.invalidate(paidUsersProvider);
      ref.invalidate(debtorsProvider);
      ref.invalidate(allUsersProvider);
      ref.invalidate(userPaymentHistoryProvider(payment.userId));
      ref.invalidate(userPendingOrdersProvider(payment.userId));
      ref.invalidate(globalPaymentsProvider);
    } finally {
      if (mounted) state = false;
    }
  }
}
