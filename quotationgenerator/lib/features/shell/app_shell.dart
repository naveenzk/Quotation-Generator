import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../search/global_search.dart';

/// Root layout: left navigation rail + content area.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    (path: '/dashboard', icon: Icons.dashboard_outlined, selected: Icons.dashboard, label: 'Dashboard'),
    (path: '/customers', icon: Icons.people_outline, selected: Icons.people, label: 'Customers'),
    (path: '/furniture', icon: Icons.chair_outlined, selected: Icons.chair, label: 'Furniture'),
    (path: '/categories', icon: Icons.category_outlined, selected: Icons.category, label: 'Categories'),
    (path: '/quotations', icon: Icons.description_outlined, selected: Icons.description, label: 'Quotations'),
    (path: '/settings', icon: Icons.settings_outlined, selected: Icons.settings, label: 'Settings'),
    (path: '/about', icon: Icons.info_outline, selected: Icons.info, label: 'About'),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index =
        _destinations.indexWhere((d) => location.startsWith(d.path));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final index = _currentIndex(context);
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 200,
            color: AppTheme.surfaceGrey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppTheme.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: const Text('Q',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text('Quotation Generator',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: OutlinedButton.icon(
                    onPressed: () => showGlobalSearch(context),
                    icon: const Icon(Icons.search, size: 18),
                    label: const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Search…',
                          style: TextStyle(fontWeight: FontWeight.w400)),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textSecondary,
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        _NavTile(
                          icon: i == index
                              ? _destinations[i].selected
                              : _destinations[i].icon,
                          label: _destinations[i].label,
                          selected: i == index,
                          onTap: () => context.go(_destinations[i].path),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected
            ? AppTheme.accent.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(icon,
                    size: 20,
                    color: selected
                        ? AppTheme.accent
                        : AppTheme.textSecondary),
                const SizedBox(width: 12),
                Text(label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                      color: selected
                          ? AppTheme.accent
                          : AppTheme.textPrimary,
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
