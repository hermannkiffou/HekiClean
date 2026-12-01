import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/auth_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/checkout/presentation/pages/payment_page.dart';
import '../../features/checkout/presentation/pages/schedule_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/main_shell.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/orders/presentation/pages/order_history_page.dart';
import '../../features/orders/presentation/pages/order_tracking_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/orders/domain/entities/order_status.dart';
import '../../features/profile/presentation/pages/admin_catalog_page.dart';
import '../../features/profile/presentation/pages/admin_common.dart';
import '../../features/profile/presentation/pages/admin_customers_page.dart';
import '../../features/profile/presentation/pages/admin_home_page.dart';
import '../../features/profile/presentation/pages/admin_laundries_page.dart';
import '../../features/profile/presentation/pages/admin_orders_page.dart';
import '../../features/profile/presentation/pages/admin_payments_page.dart';
import '../../features/shop/presentation/pages/admin_shop_page.dart';
import '../../features/shop/presentation/pages/shop_cart_page.dart';
import '../../features/shop/presentation/pages/shop_checkout_page.dart';
import '../../features/shop/presentation/pages/shop_order_tracking_page.dart';
import '../../features/shop/presentation/pages/shop_orders_page.dart';
import '../../features/shop/presentation/pages/shop_page.dart';
import 'app_routes.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const AuthPage(),
    ),

    // Écrans plein écran, au-dessus de la barre de navigation.
    GoRoute(
      path: AppRoutes.catalog,
      builder: (context, state) => const CatalogPage(),
    ),
    GoRoute(
      path: AppRoutes.cart,
      builder: (context, state) => const CartPage(),
    ),
    GoRoute(
      path: AppRoutes.schedule,
      builder: (context, state) => const SchedulePage(),
    ),
    GoRoute(
      path: AppRoutes.payment,
      builder: (context, state) => const PaymentPage(),
    ),
    // Boutique : le catalogue est un onglet, les autres écrans sont plein écran.
    GoRoute(
      path: AppRoutes.shopCart,
      builder: (context, state) => const ShopCartPage(),
    ),
    GoRoute(
      path: AppRoutes.shopCheckout,
      builder: (context, state) => const ShopCheckoutPage(),
    ),
    GoRoute(
      path: AppRoutes.shopOrders,
      builder: (context, state) => const ShopOrdersPage(),
    ),
    GoRoute(
      path: '/shop/tracking/:id',
      builder: (context, state) =>
          ShopOrderTrackingPage(orderId: state.pathParameters['id']!),
    ),
    // Volet administration : accès protégé, une page par section.
    ShellRoute(
      builder: (context, state, child) =>
          AdminGate(location: state.uri.path, child: child),
      routes: [
        GoRoute(
          path: AppRoutes.admin,
          builder: (context, state) => const AdminHomePage(),
        ),
        GoRoute(
          path: AppRoutes.adminCatalog,
          builder: (context, state) => const AdminCatalogPage(),
        ),
        GoRoute(
          path: AppRoutes.adminOrders,
          builder: (context, state) => AdminOrdersPage(
            initialStatus: _statusFromQuery(
              state.uri.queryParameters['status'],
            ),
            focusOrderId: state.uri.queryParameters['focus'],
          ),
        ),
        GoRoute(
          path: AppRoutes.adminCustomers,
          builder: (context, state) => const AdminCustomersPage(),
        ),
        GoRoute(
          path: AppRoutes.adminLaundries,
          builder: (context, state) => const AdminLaundriesPage(),
        ),
        GoRoute(
          path: AppRoutes.adminPayments,
          builder: (context, state) => const AdminPaymentsPage(),
        ),
        GoRoute(
          path: AppRoutes.adminShop,
          builder: (context, state) =>
              AdminShopPage(focusOrderId: state.uri.queryParameters['focus']),
        ),
      ],
    ),
    GoRoute(
      path: '/tracking/:id',
      builder: (context, state) =>
          OrderTrackingPage(orderId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const NotificationsPage(),
    ),

    // Onglets principaux.
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: AppRoutes.orders,
          builder: (context, state) => const OrderHistoryPage(),
        ),
        GoRoute(
          path: AppRoutes.shop,
          builder: (context, state) => const ShopPage(),
        ),
        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfilePage(),
        ),
      ],
    ),
  ],
);

OrderStatus? _statusFromQuery(String? value) {
  for (final status in OrderStatus.values) {
    if (status.name == value) return status;
  }
  return null;
}
