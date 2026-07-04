import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolcruz/presentation/admin/shared/widgets/admin_sidebar.dart';

final GlobalKey<ScaffoldState> adminScaffoldKey = GlobalKey<ScaffoldState>();

class AdminLayout extends ConsumerWidget {
  final Widget child;
  const AdminLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A simple responsive layout checking screen width
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      key: adminScaffoldKey,
      drawer: isDesktop ? null : _buildDrawer(context, ref),
      body: Row(
        children: [
          if (isDesktop) _buildSidebar(context, ref),
          if (isDesktop) const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref) {
    return const Drawer(child: AdminSidebar());
  }

  Widget _buildSidebar(BuildContext context, WidgetRef ref) {
    return const SizedBox(width: 250, child: AdminSidebar());
  }
}
