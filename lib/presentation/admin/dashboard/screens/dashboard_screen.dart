import 'package:isolcruz/presentation/shared/widgets/custom_button.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_empty_state.dart';
import 'package:isolcruz/presentation/shared/widgets/custom_snackbar.dart';

import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/config/theme/colors.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';
import '../providers/admin_dashboard_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_error_widget.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(adminDashboardProvider);

    return Scaffold(
      appBar: const AdminAppBar(),
      body: dashboardAsync.when(
        data: (data) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(adminDashboardProvider);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _buildKPIs(context, data),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Gestionar Menú del Día',
                  icon: const Icon(Icons.restaurant_menu),
                  onPressed: () {
                    context.push('/admin/menu');
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Personal con Deudas',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _buildDebtorsTable(context, data),
              ],
            ),
          );
        },
        loading: () => const CustomLoader(text: 'Cargando métricas...'),
        error: (e, st) => CustomErrorWidget(
          errorMessage: 'No se pudieron cargar las métricas:\n$e',
          onRetry: () => ref.invalidate(adminDashboardProvider),
        ),
      ),
    );
  }

  Widget _buildKPIs(BuildContext context, DashboardData data) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiCard(
                title: 'Total\nPersonal',
                value: '${data.totalEmployees}',
                icon: Icons.people,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KpiCard(
                title: 'Solicitudes\nHoy',
                value: '${data.totalOrdersToday}',
                icon: Icons.restaurant,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
        _KpiCard(
          title: 'Deuda Acumulada',
          value: AppFormatters.formatCurrency(data.totalPendingDebt.toDouble()),
          icon: Icons.attach_money,
          color: Colors.red,
        ),
      ],
    );
  }

  Widget _buildDebtorsTable(BuildContext context, DashboardData data) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (data.userDebts.isEmpty) {
      return const CustomEmptyState(
        icon: Icons.check_circle_outline,
        message: 'No hay deudas registradas',
      );
    }

    return CustomCard(
      padding: EdgeInsets.zero,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: data.userDebts.length,
        separatorBuilder: (_, __) => Divider(
          height: 1,
          color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
        itemBuilder: (context, index) {
          final debtInfo = data.userDebts[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: isDarkMode
                  ? AppColors.primary.withOpacity(0.2)
                  : AppColors.primaryLight,
              backgroundImage: debtInfo.user.photoURL != null
                  ? NetworkImage(debtInfo.user.photoURL!)
                  : null,
              child: debtInfo.user.photoURL == null
                  ? Icon(
                      Icons.person,
                      color: isDarkMode ? AppColors.primary : Colors.white,
                    )
                  : null,
            ),
            title: Text(
              debtInfo.user.displayName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: Text(
                '${debtInfo.pendingOrders.length} pedidos pendientes',
                style: TextStyle(
                  color: isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(isDarkMode ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                AppFormatters.formatCurrency(
                  debtInfo.calculatedDebt.toDouble(),
                ),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.red.shade300 : Colors.red.shade700,
                  fontSize: 15,
                ),
              ),
            ),
            onTap: () {
              // Navegar a detalle de la persona o cobros
            },
          );
        },
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDarkMode
                  ? color.withOpacity(0.3)
                  : color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: isDarkMode ? color : color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDarkMode
                        ? Colors.grey.shade200
                        : Colors.grey.shade600,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
