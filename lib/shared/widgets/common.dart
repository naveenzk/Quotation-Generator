import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

/// Standard page scaffold with title, actions and padded body.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    required this.body,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final compact = context.isCompactWidth;
    final hPad = compact ? 16.0 : 28.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 22, hPad, 16),
          child: MaxWidthBox(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final titleBlock = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2)),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(subtitle!,
                            style: TextStyle(
                                fontSize: 12.5,
                                color: colors.textSecondary)),
                      ),
                  ],
                );
                final actionsRow = actions.isEmpty
                    ? null
                    : Wrap(spacing: 8, runSpacing: 8, children: actions);
                if (constraints.maxWidth < 480 && actionsRow != null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleBlock,
                      const SizedBox(height: 10),
                      actionsRow,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: titleBlock),
                    if (actionsRow != null) actionsRow,
                  ],
                );
              },
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
            child: MaxWidthBox(child: body),
          ),
        ),
      ],
    );
  }
}

/// Debounced search field used on list screens.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
    this.width = 260,
    this.debounce = const Duration(milliseconds: 300),
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final double width;
  final Duration debounce;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onChanged(value));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: TextField(
        controller: widget.controller,
        onChanged: _onChanged,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.search, size: 17),
          isDense: true,
        ),
      ),
    );
  }
}

/// Displays a stored image file with graceful fallback.
class StoredImage extends StatelessWidget {
  const StoredImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.chair_outlined,
  });

  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    Widget fallback() => Container(
          width: width,
          height: height,
          color: colors.surface,
          alignment: Alignment.center,
          child: Icon(fallbackIcon,
              color: colors.textSecondary,
              size: (height ?? 48) * 0.45),
        );

    Widget child;
    if (path == null || path!.isEmpty || !File(path!).existsSync()) {
      child = fallback();
    } else {
      child = Image.file(
        File(path!),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (a, b, c) => fallback(),
      );
    }

    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}

/// Empty-state placeholder for lists.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600)),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 12.5, color: colors.textSecondary)),
            ),
          if (action != null)
            Padding(padding: const EdgeInsets.only(top: 18), child: action!),
        ],
      ),
    );
  }
}

/// Shared list-page card: toolbar row (search/filters/actions) on top,
/// optional column-header row, the list body, and an entry-count footer.
/// Keeps Furniture, Categories and Quotations visually consistent.
class TableCard extends StatelessWidget {
  const TableCard({
    super.key,
    this.toolbarLeading = const [],
    this.toolbarActions = const [],
    this.header,
    required this.body,
    this.footerText,
    this.minTableWidth = 720,
  });

  /// Search/filter widgets on the left side of the toolbar.
  final List<Widget> toolbarLeading;

  /// Action buttons on the right side of the toolbar (e.g. "Add").
  final List<Widget> toolbarActions;

  /// Column-header row content (rendered on the surface-tinted strip).
  final Widget? header;

  final Widget body;
  final String? footerText;

  /// Minimum width the header+row columns need to stay readable. Below
  /// this, the table scrolls horizontally instead of squeezing columns.
  final double minTableWidth;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (toolbarLeading.isNotEmpty || toolbarActions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final leading = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: toolbarLeading,
                  );
                  final actions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: toolbarActions,
                  );
                  if (constraints.maxWidth < 620) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (toolbarLeading.isNotEmpty) leading,
                        if (toolbarLeading.isNotEmpty &&
                            toolbarActions.isNotEmpty)
                          const SizedBox(height: 8),
                        if (toolbarActions.isNotEmpty)
                          Align(
                              alignment: Alignment.centerRight,
                              child: actions),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: leading),
                      actions,
                    ],
                  );
                },
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final headerBar = header == null
                    ? null
                    : Container(
                        color: colors.surface,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: header,
                      );
                final table = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (headerBar != null) headerBar,
                    Expanded(child: body),
                  ],
                );
                if (constraints.maxWidth >= minTableWidth) return table;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: minTableWidth,
                    height: constraints.maxHeight,
                    child: table,
                  ),
                );
              },
            ),
          ),
          if (footerText != null)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.border)),
              ),
              child: Text(
                footerText!,
                style: TextStyle(
                    fontSize: 11.5, color: colors.textSecondary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Header cell text style for [TableCard] column headers.
TextStyle tableHeaderStyle(BuildContext context) => TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.of(context).textSecondary,
    );

/// Section heading in the reference style: accent-colored icon + bold label,
/// with optional trailing widgets (e.g. an "Add Item" button).
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing = const [],
  });

  final IconData icon;
  final String title;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        Icon(icon, size: 17, color: colors.primary),
        const SizedBox(width: 7),
        Expanded(
          child: Text(title,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: colors.text)),
        ),
        ...trailing,
      ],
    );
  }
}

/// Status tag with semantic colors.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(label.toUpperCase(),
          style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: color)),
    );
  }
}

/// Snackbar helpers.
void showSuccess(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: const Color(0xFF2E7D32),
    ));
}

void showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: const Color(0xFFC62828),
    ));
}

/// Confirmation dialog; resolves to true when confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
