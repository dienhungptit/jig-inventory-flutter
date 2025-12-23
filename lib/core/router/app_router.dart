import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/jig.dart';
import '../../features/detail/detail_screen.dart';
import '../../features/search/search_screen.dart';

final RouteObserver<PageRoute<dynamic>> routeObserver =
    RouteObserver<PageRoute<dynamic>>();

/// Cấu hình router GoRouter để điều hướng 2 màn chính.
final GoRouter appRouter = GoRouter(
  observers: [routeObserver],
  routes: [
    GoRoute(
      path: '/',
      name: 'search',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: '/detail',
      name: 'detail',
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Jig) {
          return DetailScreen(jig: extra);
        }
        final code = state.uri.queryParameters['code'];
        return DetailScreen(
          jig: Jig(
            code: code ?? 'N/A',
            name: 'Không có dữ liệu',
            location: '-',
            quantity: 0,
            note: 'Thiếu tham số Jig',
            vendor: '-',
            imageUrl: '',
            safetyInventory: 0,
            imageBytes: null,
          ),
        );
      },
    ),
  ],
);

