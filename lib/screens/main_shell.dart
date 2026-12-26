import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'advice_screen.dart';
import 'assistant_screen.dart';
import 'crops_screen.dart';
import 'dashboard_screen.dart';
import 'marketplace_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _navigateTo(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onNavigateToCrops: () => _navigateTo(1),
      ),
      const CropsScreen(),
      const AdviceScreen(),
      const AssistantScreen(),
      const MarketplaceScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateTo,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
        indicatorColor: Theme.of(context).colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.home),
            selectedIcon: Icon(LucideIcons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.sprout),
            selectedIcon: Icon(LucideIcons.sprout),
            label: 'Cultures',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.bookOpen),
            selectedIcon: Icon(LucideIcons.bookOpen),
            label: 'Conseils',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.bot),
            selectedIcon: Icon(LucideIcons.bot),
            label: 'IA',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.shoppingBag),
            selectedIcon: Icon(LucideIcons.shoppingBag),
            label: 'Marché',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.settings2),
            selectedIcon: Icon(LucideIcons.settings2),
            label: 'Réglages',
          ),
        ],
      ),
    );
  }
}
