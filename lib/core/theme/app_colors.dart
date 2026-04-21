import 'package:flutter/material.dart';

/// Минималистичная цветовая схема в стиле Apple с розовым акцентом
class AppColors {
  // Акцентный цвет - элегантный розовый (для светлой темы)
  static const Color primary = Color(0xFFFF2D55); // Яркий розовый (Apple Pink)
  static const Color primaryDark = Color(0xFFE5194B);
  static const Color primaryLight = Color(0xFFFF6482);

  // Розовый для тёмной темы (более мягкий, не красный)
  static const Color primaryDarkTheme =
      Color(0xFFFF6B9D); // Мягкий розовый для тёмной темы

  // Альтернативный розовый для мягких акцентов
  static const Color primarySoft = Color(0xFFFF9AA2); // Мягкий розовый

  // Состояния (минималистичные)
  static const Color success = Color(0xFF34C759); // Apple Green
  static const Color error = Color(0xFFFF3B30); // Apple Red
  static const Color warning = Color(0xFFFF9500); // Apple Orange
  static const Color info = Color(0xFF007AFF); // Apple Blue

  // Светлая тема (чистый минимализм)
  static const Color lightBackground = Color(0xFFFFFFFF); // Чистый белый
  static const Color lightSurface =
      Color(0xFFF9F9F9); // Очень светлый серый для карточек
  static const Color lightSurfaceSecondary = Color(0xFFF2F2F7); // Вторичный фон
  static const Color lightTextPrimary = Color(0xFF000000); // Чёрный текст
  static const Color lightTextSecondary = Color(0xFF8E8E93); // Серый текст
  static const Color lightTextTertiary = Color(0xFFC7C7CC); // Светло-серый
  static const Color lightBorder = Color(0xFFE5E5EA); // Тонкая граница
  static const Color lightDivider = Color(0xFFD1D1D6); // Разделитель

  // Тёмная тема (элегантный тёмный)
  static const Color darkBackground = Color(0xFF000000); // Чистый чёрный
  static const Color darkSurface =
      Color(0xFF1C1C1E); // Тёмно-серый для карточек
  static const Color darkSurfaceSecondary = Color(0xFF2C2C2E); // Вторичный фон
  static const Color darkTextPrimary = Color(0xFFFFFFFF); // Белый текст
  static const Color darkTextSecondary = Color(0xFF8E8E93); // Серый текст
  static const Color darkTextTertiary = Color(0xFF48484A); // Тёмно-серый
  static const Color darkBorder = Color(0xFF38383A); // Тонкая граница
  static const Color darkDivider = Color(0xFF48484A); // Разделитель

  // Градиенты (убираем, но оставляем для совместимости)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF2D55), Color(0xFFFF2D55)], // Плоский цвет
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF34C759), Color(0xFF34C759)], // Плоский цвет
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Метод для получения правильного primary цвета в зависимости от темы
  static Color getPrimary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? primaryDarkTheme
        : primary;
  }
}
