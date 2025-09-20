/// Route names for navigation throughout the app
class RouteNames {
  // Private constructor to prevent instantiation
  RouteNames._();

  // Authentication & Onboarding
  static const String welcome = '/';
  static const String auth = '/auth';
  static const String onboarding = '/onboarding';

  // Main app routes
  static const String dashboard = '/dashboard';
  static const String classes = '/classes';
  static const String ecDiscovery = '/ec-discovery';
  static const String roadmap = '/roadmap';
  static const String profile = '/profile';

  // Nested routes
  static const String classDetail = '/classes/:id';
  static const String studyPlan = '/classes/:id/study-plan';
  static const String ecDetail = '/ec-discovery/:id';
  static const String targetSchoolDetail = '/profile/target-schools/:id';
  static const String settings = '/profile/settings';
}
