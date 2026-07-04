import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/formatters.dart';
import '../../../admin/payments/providers/admin_payments_provider.dart'; // Para PaymentFilter
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_tab_bar.dart';
import '../providers/employee_payments_provider.dart';

class EmployeePaymentsScreen extends ConsumerWidget {
  const EmployeePaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Historial de Pagos',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            const CustomTabBar(tabs: ['Semana', 'Mes', '3 Meses']),
            Expanded(
              child: TabBarView(
                children: [
                  _EmployeePaymentHistoryTab(filter: PaymentFilter.week),
                  _EmployeePaymentHistoryTab(filter: PaymentFilter.month),
                  _EmployeePaymentHistoryTab(filter: PaymentFilter.threeMonths),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmployeePaymentHistoryTab extends ConsumerWidget {
  final PaymentFilter filter;

  const _EmployeePaymentHistoryTab({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(employeePaymentsProvider(filter));

    return paymentsAsync.when(
      data: (payments) {
        if (payments.isEmpty) {
          return const CustomEmptyState(
            icon: Icons.payments_outlined,
            message: 'No hay pagos registrados en este periodo.',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(employeePaymentsProvider(filter));
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final payment = payments[index];

              return CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: const Text(
                    'Pago Confirmado',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Registrado: ${AppFormatters.formatDateTimeRelative(payment.date)}',
                  ),
                  trailing: Text(
                    AppFormatters.formatCurrency(payment.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const CustomLoader(text: 'Cargando historial...'),
      error: (e, st) => CustomErrorWidget(
        errorMessage: 'Error al cargar pagos:\n$e',
        onRetry: () => ref.invalidate(employeePaymentsProvider(filter)),
      ),
    );
  }
}
