import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/payment_model.dart';
import '../../../shared/providers/repository_providers.dart';
import '../../../admin/payments/providers/admin_payments_provider.dart';

final employeePaymentsProvider = FutureProvider.family<List<PaymentModel>, PaymentFilter>((ref, filter) async {
  final repo = ref.watch(paymentRepositoryProvider);
  final authRepo = ref.watch(authRepositoryProvider);
  final currentUser = await authRepo.getCurrentUser();
  
  if (currentUser == null) return [];
  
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
  return await repo.getUserPaymentsSince(currentUser.uid, fromDate);
});
