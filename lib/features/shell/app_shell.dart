import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/settings_repository.dart';
import '../../shared/widgets/common.dart';

/// Below this width the nav bar drops to icon-only buttons and a smaller
/// logo so it never overflows on a narrow desktop window.
const double _navCompactWidth = 640;

/// Root layout: top bar in the FurniPro reference style — brand block on the
/// left, bordered nav buttons and the light/dark toggle on the right.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    (path: '/furniture', icon: Icons.chair_outlined, label: 'Furniture'),
    (path: '/quotations', icon: Icons.description_outlined, label: 'Quotations'),
    (path: '/settings', icon: Icons.settings_outlined, label: 'Settings'),
  ];

  String _location(BuildContext context) =>
      GoRouterState.of(context).uri.path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final location = _location(context);
    final logoPath = ref.watch(companyInfoProvider).value?.logoPath;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: colors.card,
              border: Border(bottom: BorderSide(color: colors.border)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < _navCompactWidth;
                return Row(
                  children: [
                    _HoverScale(
                      child: InkWell(
                        onTap: () => context.go('/quotations/new'),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: StoredImage(
                            path: logoPath,
                            width: compact ? 40 : 132,
                            height: 36,
                            fit: BoxFit.contain,
                            borderRadius: BorderRadius.circular(6),
                            fallbackIcon: Icons.business_outlined,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 8),
                    for (final d in _destinations) ...[
                      _NavButton(
                        icon: d.icon,
                        label: d.label,
                        showLabel: !compact,
                        selected: location.startsWith(d.path),
                        onTap: () => context.go(d.path),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Container(
                      width: 1,
                      height: 22,
                      color: colors.border,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    _ThemeToggle(
                      isDark: isDark,
                      onTap: () => ref.read(settingsRepositoryProvider).set(
                          SettingKeys.themeMode, isDark ? 'light' : 'dark'),
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Sun/moon button that flips the app between light and dark mode.
class _ThemeToggle extends StatefulWidget {
  const _ThemeToggle({required this.isDark, required this.onTap});

  final bool isDark;
  final VoidCallback onTap;

  @override
  State<_ThemeToggle> createState() => _ThemeToggleState();
}

class _ThemeToggleState extends State<_ThemeToggle> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Tooltip(
      message: widget.isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _hovered ? colors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              border: Border.all(color: colors.border),
            ),
            child: Icon(
              widget.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 17,
              color: _hovered ? colors.text : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bordered top-bar navigation button (reference style) with hover feedback.
class _NavButton extends StatefulWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.showLabel = true,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final selected = widget.selected;

    final Color background;
    final Color foreground;
    final Color borderColor;
    if (selected) {
      background = colors.primary.withValues(alpha: 0.10);
      foreground = colors.primary;
      borderColor = colors.primary.withValues(alpha: 0.35);
    } else if (_hovered) {
      background = colors.surface;
      foreground = colors.text;
      borderColor = colors.border;
    } else {
      background = Colors.transparent;
      foreground = colors.textSecondary;
      borderColor = colors.border;
    }

    final button = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      padding: EdgeInsets.symmetric(
          horizontal: widget.showLabel ? 12 : 9, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(widget.icon, size: 16, color: foreground),
          if (widget.showLabel) ...[
            const SizedBox(width: 6),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: foreground,
              ),
            ),
          ],
        ],
      ),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: widget.showLabel
            ? button
            : Tooltip(message: widget.label, child: button),
      ),
    );
  }
}

/// Subtle scale-on-hover wrapper for the logo.
class _HoverScale extends StatefulWidget {
  const _HoverScale({required this.child});

  final Widget child;

  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.03 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}
