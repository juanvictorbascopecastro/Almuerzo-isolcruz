import 'package:flutter/material.dart';
import 'package:isolcruz/config/theme/colors.dart';

class CustomTabBar extends StatelessWidget {
  final List<String> tabs;
  final TabController? controller;
  final Function(int)? onTap;

  const CustomTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: TabBar(
        controller: controller,
        indicatorColor: Colors.white,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        onTap: onTap,
        tabs: tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }
}
