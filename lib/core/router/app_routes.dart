class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const home = '/home';
  static const orders = '/orders';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const admin = '/admin';
  static const adminCatalog = '/admin/catalog';
  static const adminOrders = '/admin/orders';
  static const adminCustomers = '/admin/customers';
  static const adminLaundries = '/admin/laundries';
  static const adminPayments = '/admin/payments';
  static const adminShop = '/admin/shop';
  static const catalog = '/catalog';
  static const cart = '/cart';
  static const schedule = '/schedule';
  static const payment = '/payment';

  // Boutique
  static const shop = '/shop';
  static const shopCart = '/shop/cart';
  static const shopCheckout = '/shop/checkout';
  static const shopOrders = '/shop/orders';
  static String shopTracking(String orderId) => '/shop/tracking/$orderId';

  static String tracking(String orderId) => '/tracking/$orderId';
}
