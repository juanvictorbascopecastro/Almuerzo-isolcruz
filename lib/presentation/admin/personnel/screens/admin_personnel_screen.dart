import 'package:flutter_riverpod/misc.dart';

import '../../../../core/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:isolcruz/config/theme/colors.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_app_bar.dart';
import 'package:isolcruz/data/models/user_model.dart';
import '../providers/admin_personnel_provider.dart';
import '../../payments/providers/admin_payments_provider.dart';
import '../../../shared/widgets/custom_card.dart';
import '../../../shared/widgets/custom_loader.dart';
import '../../../shared/widgets/custom_empty_state.dart';
import '../../../shared/widgets/custom_error_widget.dart';
import '../../../shared/widgets/custom_snackbar.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_tab_bar.dart';
import '../../payments/screens/admin_payment_detail_screen.dart';

class AdminPersonnelScreen extends ConsumerWidget {
  const AdminPersonnelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPerformingAction = ref.watch(personnelActionProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: const AdminAppBar(),
        body: Stack(
          children: [
            Column(
              children: [
                const CustomTabBar(tabs: ['Todos', 'Por Cobrar', 'Pagados']),
                Expanded(
                  child: TabBarView(
                    children: [
                      _PersonnelTab(
                        provider: adminPersonnelProvider, // fetch all users
                        emptyMessage: 'No hay personal registrado.',
                      ),
                      _PersonnelTab(
                        provider: debtorsProvider,
                        emptyMessage: 'No hay personal con deudas.',
                      ),
                      _PersonnelTab(
                        provider: paidUsersProvider,
                        emptyMessage: 'No hay personal pagado al día.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isPerformingAction)
              Container(
                color: Colors.black26,
                child: const CustomLoader(text: 'Procesando...'),
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonnelTab extends ConsumerWidget {
  final ProviderBase<AsyncValue<List<UserModel>>> provider;
  final String emptyMessage;

  const _PersonnelTab({required this.provider, required this.emptyMessage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(provider);

    return usersAsync.when(
      data: (users) {
        if (users.isEmpty) {
          return CustomEmptyState(
            icon: Icons.group_off_outlined,
            message: emptyMessage,
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(provider);
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return _PersonnelListItem(user: user);
            },
          ),
        );
      },
      loading: () => const CustomLoader(text: 'Cargando personal...'),
      error: (e, st) => CustomErrorWidget(
        errorMessage: 'Error al cargar:\n$e',
        onRetry: () => ref.invalidate(provider),
      ),
    );
  }
}

class _PersonnelListItem extends ConsumerWidget {
  final UserModel user;

  const _PersonnelListItem({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool hasAccess = user.hasAppAccess;

    return CustomCard(
      onTap: () => _showUserOptions(context, ref, user),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      borderColor: (!hasAccess || !user.isActive) ? Colors.grey.shade300 : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar Section
          Stack(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: (hasAccess && user.isActive)
                    ? AppColors.primaryLight
                    : Colors.grey.shade300,
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null
                    ? Text(
                        user.displayName.isNotEmpty
                            ? user.displayName.substring(0, 1).toUpperCase()
                            : '?',
                        style: TextStyle(
                          color: (hasAccess && user.isActive)
                              ? Colors.white
                              : Colors.grey.shade600,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              if (hasAccess && user.isActive)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green.shade500,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // User Info Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name and email
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    user.displayName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    user.email,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 12),
                // Bottom Row (Badge & Registration Date)
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: !hasAccess
                            ? _buildPendingBadge()
                            : _buildDebtBadge(user.totalDebt.toDouble()),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Reg: ${AppFormatters.formatDate(user.createdAt)}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Text(
        'Pendiente de Aprobación',
        style: TextStyle(
          color: Colors.orange.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildDebtBadge(double debt) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: debt > 0 ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: debt > 0 ? Colors.red.shade200 : Colors.green.shade200,
        ),
      ),
      child: Text(
        'Deuda: ${AppFormatters.formatCurrency(debt)}',
        style: TextStyle(
          color: debt > 0 ? Colors.red.shade700 : Colors.green.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  void _showUserOptions(BuildContext context, WidgetRef ref, UserModel user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Text(
                  'Opciones: ${user.displayName}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (!user.hasAppAccess)
                ListTile(
                  leading: const FaIcon(FontAwesomeIcons.userShield, color: Colors.orange, size: 20),
                  title: const Text('Conceder Permisos de App'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _handleGrantAccess(context, ref, user);
                  },
                )
              else ...[
                ListTile(
                  leading: const FaIcon(FontAwesomeIcons.fileInvoiceDollar, color: Colors.green, size: 20),
                  title: const Text('Ver Pagos y Deudas'),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminPaymentDetailScreen(user: user),
                      ),
                    );
                  },
                ),
                SwitchListTile(
                  secondary: FaIcon(
                    user.isActive ? FontAwesomeIcons.userCheck : FontAwesomeIcons.userLargeSlash,
                    color: user.isActive ? AppColors.primary : Colors.grey,
                    size: 20,
                  ),
                  title: Text(
                    user.isActive ? 'Usuario Activo' : 'Usuario Inactivo',
                  ),
                  value: user.isActive,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    ref
                        .read(personnelActionProvider.notifier)
                        .toggleUserActiveStatus(user, val);
                    Navigator.pop(ctx);
                  },
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleGrantAccess(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Otorgar Acceso'),
        content: Text(
          '¿Deseas conceder el permiso de usar la app de almuerzos a ${user.displayName}?',
        ),
        actions: [
          CustomButton(
            text: 'Cancelar',
            variant: ButtonVariant.text,
            isFullWidth: false,
            onPressed: () => Navigator.pop(ctx, false),
          ),
          CustomButton(
            text: 'Conceder',
            isFullWidth: false,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        await ref.read(personnelActionProvider.notifier).grantAppAccess(user);
        if (context.mounted) {
          CustomSnackbar.showSuccess(context, 'Permisos concedidos');
        }
      } catch (e) {
        if (context.mounted) {
          CustomSnackbar.showError(context, 'Error: $e');
        }
      }
    }
  }
}
