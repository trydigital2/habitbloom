import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.child});

  final Widget child;

  static const List<String> _destinations = <String>[
    '/home',
    '/habits',
    '/statistics',
    '/achievements',
    '/profile',
  ];

  static const List<IconData> _icons = <IconData>[
    Icons.home_rounded,
    Icons.checklist_rounded,
    Icons.bar_chart_rounded,
    Icons.emoji_events_outlined,
    Icons.person_outline_rounded,
  ];

  static const List<String> _labels = <String>[
    AppStrings.today,
    AppStrings.myHabits,
    AppStrings.statistics,
    AppStrings.achievements,
    AppStrings.profile,
  ];

  int _indexFor(String path) {
    for (var i = 0; i < _destinations.length; i++) {
      if (path == _destinations[i] || path.startsWith('${_destinations[i]}/')) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _indexFor(location);
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: index,
          onTap: (value) {
            if (value != index) context.go(_destinations[value]);
          },
          items: List<BottomNavigationBarItem>.generate(
            _destinations.length,
            (i) => BottomNavigationBarItem(
              icon: Icon(_icons[i]),
              activeIcon: Icon(
                _icons[i],
                color: i == 0 ? AppColors.primary : null,
              ),
              label: _labels[i],
            ),
          ),
        ),
      ),
    );
  }
}
