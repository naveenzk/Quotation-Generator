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
                  // A malformed id (bad deep link, stale bookmark) must not
                  // be treated the same as "no id" — that would silently
                  // open a blank new quotation instead of a not-found error.
                  // -1 can never match a real row, so it falls through to
                  // QuotationBuilderScreen's existing "Quotation not found"
                  // handling in _load().
                  final id =
                      int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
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
