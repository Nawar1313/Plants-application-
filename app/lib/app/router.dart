import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/otp_screen.dart';
import '../features/my_plants/presentation/greenhouse_screen.dart';
import '../features/my_plants/presentation/plant_screen.dart';
import '../features/my_plants/presentation/scan_qr_screen.dart';
import '../features/store/presentation/store_screen.dart';
import '../features/store/presentation/product_screen.dart';
import '../features/store/presentation/cart_screen.dart';
import '../features/store/presentation/checkout_screen.dart';
import '../features/devices/presentation/device_pair_screen.dart';
import '../features/devices/presentation/device_dashboard_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import 'shell.dart';

part 'router.g.dart';

@riverpod
GoRouter router(Ref ref) {
  return GoRouter(
    initialLocation: '/plants',
    redirect: (context, state) {
      // Auth guard added in M1 when auth provider exists
      return null;
    },
    routes: [
      // Auth
      GoRoute(path: '/login', builder: (ctx, _) => const LoginScreen()),
      GoRoute(path: '/otp', builder: (ctx, s) => OtpScreen(phone: s.uri.queryParameters['phone'] ?? '')),

      // Main shell with bottom nav
      ShellRoute(
        builder: (ctx, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/plants',
            builder: (ctx, _) => const GreenhouseScreen(),
            routes: [
              GoRoute(path: ':id', builder: (ctx, s) => PlantScreen(plantId: s.pathParameters['id']!)),
              GoRoute(path: 'scan', builder: (ctx, _) => const ScanQrScreen()),
            ],
          ),
          GoRoute(
            path: '/store',
            builder: (ctx, _) => const StoreScreen(),
            routes: [
              GoRoute(path: ':id', builder: (ctx, s) => ProductScreen(productId: s.pathParameters['id']!)),
              GoRoute(path: 'cart', builder: (ctx, _) => const CartScreen()),
              GoRoute(path: 'checkout', builder: (ctx, _) => const CheckoutScreen()),
            ],
          ),
          GoRoute(
            path: '/notifications',
            builder: (ctx, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (ctx, _) => const ProfileScreen(),
            routes: [
              GoRoute(path: 'device-pair', builder: (ctx, _) => const DevicePairScreen()),
              GoRoute(path: 'device/:id', builder: (ctx, s) => DeviceDashboardScreen(deviceId: s.pathParameters['id']!)),
            ],
          ),
        ],
      ),
    ],
  );
}
