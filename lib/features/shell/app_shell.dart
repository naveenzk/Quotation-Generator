import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common.dart';
import '../search/global_search.dart';

/// Root layout: top navigation bar + content area (no sidebar).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    (path: '/furniture', icon: Icons.chair_outlined, selected: Icons.chair, label: 'Furniture'),
    (path: '/categories', icon: Icons.category_outlined, selected: Icons.category, label: 'Categories'),
    (path: '/quotations', icon: Icons.description_outlined, selected: Icons.description, label: 'Quotations'),
    (path: '/settings', icon: Icons.settings_outlined, selected: Icons.settings, label: 'Settings'),
  ];

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index =
        _destinations.indexWhere((d) => location.startsWith(d.path));
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = _currentIndex(context);
    final logoPath = ref.watch(companyInfoProvider).value?.logoPath;
    return Scaffold(
      body: Column(
        children: [
          Container(
            color: AppTheme.surfaceGrey,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                StoredImage(
                  path: logoPath,
                  width: 120,
                  height: 32,
                  fit: BoxFit.contain,
                  borderRadius: BorderRadius.circular(6),
                  fallbackIcon: Icons.business_outlined,
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        _NavButton(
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
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => showGlobalSearch(context),
                  icon: const Icon(Icons.search, size: 18),
                  label: const Text('Search…'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textSecondary,
                    backgroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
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
    return Material(
      color: selected
          ? AppTheme.accent.withValues(alpha: 0.12)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 18,
                  color:
                      selected ? AppTheme.accent : AppTheme.textSecondary),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? AppTheme.accent : AppTheme.textPrimary,
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
