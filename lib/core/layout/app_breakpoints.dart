/// Responsive layout breakpoints for mobile, tablet, and desktop/web.
abstract final class AppBreakpoints {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;
  static const double maxContentWidth = 1200;

  static ScreenSize sizeForWidth(double width) {
    if (width <= mobileMax) {
      return ScreenSize.mobile;
    }
    if (width <= tabletMax) {
      return ScreenSize.tablet;
    }
    return ScreenSize.desktop;
  }
}

/// Viewport classification derived from [AppBreakpoints].
enum ScreenSize { mobile, tablet, desktop }
