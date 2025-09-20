/// Consistent spacing system based on 8px grid
class AppSpacing {
  // Private constructor to prevent instantiation
  AppSpacing._();

  // Base unit (8px)
  static const double _baseUnit = 8.0;

  // Spacing scale
  static const double xs = _baseUnit * 0.5; // 4px - Tight spacing
  static const double sm = _baseUnit * 1.0; // 8px - Small spacing
  static const double md = _baseUnit * 1.5; // 12px - Medium spacing
  static const double lg = _baseUnit * 2.0; // 16px - Default spacing
  static const double xl = _baseUnit * 3.0; // 24px - Large spacing
  static const double xxl = _baseUnit * 4.0; // 32px - Section spacing
  static const double xxxl = _baseUnit * 6.0; // 48px - Page spacing

  // Semantic spacing
  static const double cardPadding = xl; // 24px
  static const double compactPadding = lg; // 16px
  static const double pagePadding = lg; // 16px
  static const double sectionSpacing = xxl; // 32px
  static const double itemSpacing = lg; // 16px
  static const double relatedItemSpacing = sm; // 8px
}
