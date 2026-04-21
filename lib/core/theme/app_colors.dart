import 'package:flutter/material.dart';

/// Цветовая схема приложения согласно ТЗ
class AppColors {
  // Акцентный цвет - спокойный синий
  static const Color primary = Color(0xFF2563EB); // Синий
  static const Color primaryDark = Color(0xFF1E40AF);
  static const Color primaryLight = Color(0xFF60A5FA);

  // Состояния
  static const Color success = Color(0xFF10B981); // Зелёный
  static const Color error = Color(0xFFEF4444); // Красный
  static const Color warning = Color(0xFFF59E0B); // Оранжевый
  static const Color info = Color(0xFF3B82F6);

  // Светлая тема
  static const Color lightBackground = Color(0xFFF8FAFC); // Очень светлый серый
  static const Color lightSurface = Color(0xFFFFFFFF); // Белый для карточек
  static const Color lightTextPrimary = Color(0xFF0F172A); // Основной текст
  static const Color lightTextSecondary = Color(0xFF64748B); // Второстепенный
  static const Color lightTextTertiary = Color(0xFF94A3B8); // Вспомогательный
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Тёмная тема
  static const Color darkBackground = Color(0xFF0F172A); // Тёмно-серый
  static const Color darkSurface =
      Color(0xFF1E293B); // Чуть светлее для карточек
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Основной текст
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Второстепенный
  static const Color darkTextTertiary = Color(0xFF64748B); // Вспомогательный
  static const Color darkBorder = Color(0xFF334155);

  // Градиенты
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
