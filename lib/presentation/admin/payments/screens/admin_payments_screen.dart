import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';

import '../providers/admin_payments_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_tab_bar.dart';
import '../../../shared/widgets/custom_confirm_dialog.dart';
import '../../../shared/widgets/custom_snackbar.dart';

class AdminPaymentsScreen extends ConsumerWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const AdminAppBar(),
        body: Column(
          children: [
            const CustomTabBar(tabs: ['Hoy', 'Semana', 'Mes']),
            Expanded(
              child: TabBarView(
                children: [
                  _PaymentHistoryTab(filter: PaymentFilter.today),
                  _PaymentHistoryTab(filter: PaymentFilter.week),
                  _PaymentHistoryTab(filter: PaymentFilter.month),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentHistoryTab extends ConsumerWidget {
  final PaymentFilter filter;

  const _PaymentHistoryTab({required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(globalPaymentsProvider(filter));
    final allUsersAsync = ref.watch(allUsersProvider);

    return paymentsAsync.when(
      data: (payments) {
        if (payments.isEmpty) {
          return const CustomEmptyState(
            icon: Icons.payments_outlined,
            message: 'No hay pagos registrados en este periodo.',
          );
        }

        final users = allUsersAsync.value ?? [];

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(globalPaymentsProvider(filter));
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: payments.length,
            itemBuilder: (context, index) {
              final payment = payments[index];
              String userName = 'Usuario Desconocido';
              try {
                final user = users.firstWhere((u) => u.uid == payment.userId);
                userName = user.displayName;
              } catch (_) {}

              return CustomCard(
                margin: const EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.check, color: Colors.white),
                  ),
                  title: Text(
                    userName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Registrado: ${AppFormatters.formatDateTimeRelative(payment.date)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppFormatters.formatCurrency(payment.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await CustomConfirmDialog.show(
                            context: context,
                            title: 'Anular Pago',
                            message:
                                '¿Estás seguro de anular este pago?\n\nLas órdenes volverán a estar pendientes y se restaurará la deuda.',
                            confirmText: 'Anular',
                            isDestructive: true,
                          );
                          if (confirm == true) {
                            await ref
                                .read(paymentCancellationProvider.notifier)
                                .cancelPayment(payment);
                            if (context.mounted) {
                              CustomSnackbar.showSuccess(
                                context,
                                'Pago anulado correctamente',
                              );
                            }
                          }
                        },
                      ),
                    ],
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
        onRetry: () => ref.invalidate(globalPaymentsProvider(filter)),
      ),
    );
  }
}
