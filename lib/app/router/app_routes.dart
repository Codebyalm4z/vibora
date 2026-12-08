/// Central route path definitions for VIBORA.
abstract final class AppRoutes {
  static const String home = '/';
  static const String explore = '/explore';
  static const String nearby = '/nearby';
  static const String search = '/search';
  static const String saved = '/saved';

  static const String stations = '/stations';
  static const String stationDetail = '/stations/:slug';
  static const String moods = '/moods';
  static const String cafeDetail = '/cafes/:id';

  static const String auth = '/auth';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String profile = '/profile';

  static String stationDetailPath(String slug) => '/stations/$slug';
  static String cafeDetailPath(String id) => '/cafes/$id';
}
