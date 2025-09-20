/// Application-wide constants
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // App Information
  static const String appName = 'collegemap.ai';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'AI-powered student success platform for college preparation';

  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 250);
  static const Duration animationSlow = Duration(milliseconds: 400);

  // Shimmer Duration
  static const Duration shimmerDuration = Duration(milliseconds: 1500);

  // Performance Targets
  static const Duration coldStartTarget = Duration(milliseconds: 2500);
  static const Duration homeRenderTarget = Duration(milliseconds: 200);

  // Touch Target Sizes (for accessibility)
  static const double minTouchTarget = 44.0;
  static const double preferredTouchTarget = 48.0;

  // Border Radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;

  // Elevation
  static const double elevationNone = 0.0;
  static const double elevationLow = 1.0;
  static const double elevationMedium = 3.0;
  static const double elevationHigh = 6.0;

  // API Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectTimeout = Duration(seconds: 10);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Local Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userProfileKey = 'user_profile';
  static const String onboardingCompleteKey = 'onboarding_complete';
  static const String themePreferenceKey = 'theme_preference';

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int maxNameLength = 50;
  static const int maxEmailLength = 254;

  // Grade boundaries
  static const int minGrade = 9;
  static const int maxGrade = 12;
  static const double minGPA = 0.0;
  static const double maxGPA = 4.0;

  // Competitiveness scale
  static const int minCompetitiveness = 1;
  static const int maxCompetitiveness = 10;

  // Target schools limits
  static const int maxTargetSchools = 5;
  static const int minTargetSchools = 1;

  // Travel radius limits (in kilometers)
  static const int minTravelRadius = 5;
  static const int maxTravelRadius = 100;
  static const int defaultTravelRadius = 25;

  // URLs (will be updated when we have actual endpoints)
  static const String privacyPolicyUrl = 'https://collegemap.ai/privacy';
  static const String termsOfServiceUrl = 'https://collegemap.ai/terms';
  static const String supportUrl = 'https://collegemap.ai/support';
  static const String websiteUrl = 'https://collegemap.ai';

  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String authErrorMessage = 'Authentication failed. Please sign in again.';
  static const String validationErrorMessage = 'Please check your input and try again.';

  // Success Messages
  static const String profileUpdatedMessage = 'Profile updated successfully!';
  static const String targetSchoolAddedMessage = 'Target school added successfully!';
  static const String studyPlanGeneratedMessage = 'Study plan generated successfully!';
}
