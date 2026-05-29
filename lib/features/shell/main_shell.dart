import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';
import '../customers/customers_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../expenses/expenses_screen.dart';
import '../shop/shop_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [
    (icon: Icons.home_outlined, active: Icons.home, label: 'Home'),
    (icon: Icons.grid_view_outlined, active: Icons.grid_view_rounded, label: 'Products'),
    (icon: Icons.person_outline, active: Icons.person, label: 'Customers'),
    (icon: Icons.more_horiz, active: Icons.more_horiz, label: 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screens = [
      DashboardScreen(onGoToInventory: () => setState(() => _index = 1)),
      const ShopScreen(),
      const CustomersScreen(),
      const ExpensesScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Logout',
          icon: const Icon(Icons.logout_rounded),
          onPressed: () => context.read<AppState>().logout(),
        ),
        title: Text(
          _index == 1 ? 'ALL PRODUCTS' : AppConstants.appName,
          style: _index == 1
              ? theme.appBarTheme.titleTextStyle
              : AppTheme.brandLogoStyle.copyWith(
                  fontSize: 24,
                  color: theme.colorScheme.onSurface,
                ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Messages',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () => setState(() => _index = 2),
          ),
          IconButton(
            tooltip: 'New order',
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () => setState(() => _index = 1),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: screens,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.dividerColor,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          height: 68,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: [
            for (final tab in _tabs)
              NavigationDestination(
                icon: Icon(tab.icon),
                selectedIcon: Icon(tab.active),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}

