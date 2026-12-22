import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'features/analytics/presentation/screens/analytics_screen.dart';
import 'features/brew_guide/presentation/screens/brew_guide_screen.dart';
import 'features/tasting_journal/presentation/screens/tasting_journal_screen.dart';

/// BrewCraft 3 sekmeli ana uygulama kabugu.
class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key});

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _currentIndex = 0;

  static const List<Widget> _screens = <Widget>[
    BrewGuideScreen(),
    TastingJournalScreen(),
    AnalyticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            if (index == _currentIndex) return;
            setState(() => _currentIndex = index);
          },
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.coffee_maker_rounded),
              selectedIcon: Icon(Icons.coffee_maker_rounded),
              label: 'Rehber',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_rounded),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Günlük',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_rounded),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Analiz',
            ),
          ],
        ),
      ),
    );
  }
}
