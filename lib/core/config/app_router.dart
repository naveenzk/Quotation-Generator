import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/products/products_screen.dart';
import '../../features/quotations/quotation_builder_screen.dart';
import '../../features/quotations/quotations_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shell/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    // The app opens directly into quotation creation — no dashboard.
    initialLocation: '/quotations/new',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/furniture',
            builder: (context, state) => const ProductsScreen(),
          ),
          // Categories now live inside the Furniture screen; keep the old
          // path working for anything that still links to it.
          GoRoute(
            path: '/categories',
            redirect: (context, state) => '/furniture',
          ),
          GoRoute(
            path: '/quotations',
            builder: (context, state) => const QuotationsScreen(),
            routes: [
              GoRoute(
                path: 'new',
                builder: (context, state) => const QuotationBuilderScreen(),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final id =
                      int.tryParse(state.pathParameters['id'] ?? '');
                  return QuotationBuilderScreen(quotationId: id);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
