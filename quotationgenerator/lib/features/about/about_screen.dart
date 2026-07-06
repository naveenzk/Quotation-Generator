import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyInfoProvider).value;

    return PageScaffold(
      title: 'About',
      body: Center(
        child: Card(
          child: Container(
            width: 460,
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppTheme.accent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Text('Q',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 32)),
                ),
                const SizedBox(height: 16),
                const Text('Quotation Generator',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Version 1.0.0',
                    style: TextStyle(
                        fontSize: 13, color: AppTheme.textSecondary)),
                const SizedBox(height: 20),
                const Text(
                  'Professional quotation generator for furniture businesses. '
                  'Manage your catalog, customers and quotations, and export '
                  'beautiful PDF quotes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, height: 1.5),
                ),
                if (company != null) ...[
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text('Licensed to',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                          letterSpacing: 1.2)),
                  const SizedBox(height: 4),
                  Text(company.name,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  if (company.website.isNotEmpty)
                    Text(company.website,
                        style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary)),
                ],
                const SizedBox(height: 24),
                const Text('Built with Flutter · Data stored locally',
                    style: TextStyle(
                        fontSize: 11.5, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
