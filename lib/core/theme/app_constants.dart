import 'package:flutter/material.dart';

/// Константы для отступов согласно сетке 8px
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // Горизонтальные отступы от краёв экрана
  static const double screenHorizontalPadding = 16.0;
  static const double screenHorizontalPaddingTablet = 24.0;

  // Отступы между карточками
  static const double cardSpacing = 12.0;

  // Внутренние отступы карточек
  static const double cardPadding = 16.0;
}

/// Константы для скругления углов
class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;

  // Скругление для карточек, кнопок, полей ввода
  static const double button = 12.0;
  static const double card = 16.0;
  static const double input = 12.0;
  static const double image = 12.0;

  // BorderRadius объекты
  static const BorderRadius buttonRadius =
      BorderRadius.all(Radius.circular(button));
  static const BorderRadius cardRadius =
      BorderRadius.all(Radius.circular(card));
  static const BorderRadius inputRadius =
      BorderRadius.all(Radius.circular(input));
  static const BorderRadius imageRadius =
      BorderRadius.all(Radius.circular(image));
}

/// Константы для размеров
class AppSizes {
  // Минимальный размер области нажатия (WCAG)
  static const double minTouchTarget = 44.0;

  // Высота элементов
  static const double buttonHeight = 48.0;
  static const double inputHeight = 56.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 64.0;

  // Размеры иконок
  static const double iconXs = 16.0;
  static const double iconSm = 20.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;
  static const double iconXl = 48.0;

  // Размеры аватаров
  static const double avatarSm = 32.0;
  static const double avatarMd = 48.0;
  static const double avatarLg = 64.0;
  static const double avatarXl = 96.0;

  // Максимальная ширина контента на больших экранах
  static const double maxContentWidth = 1200.0;
  static const double maxContentWidthLarge = 1400.0;

  // Breakpoints для адаптивности
  static const double mobileBreakpoint = 768.0;
  static const double tabletBreakpoint = 1024.0;
  static const double desktopBreakpoint = 1440.0;
}

/// Константы для анимаций
class AppAnimations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);

  // Стандартные кривые анимации
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve spring = Curves.elasticOut;
}

/// Константы для теней
class AppShadows {
  static List<BoxShadow> sm(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (isDark ? Colors.black : Colors.black).withOpacity(0.05),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ];
  }

  static List<BoxShadow> md(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (isDark ? Colors.black : Colors.black).withOpacity(0.1),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> lg(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (isDark ? Colors.black : Colors.black).withOpacity(0.15),
        blurRadius: 16,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static List<BoxShadow> xl(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (isDark ? Colors.black : Colors.black).withOpacity(0.2),
        blurRadius: 24,
        offset: const Offset(0, 12),
      ),
    ];
  }
}
