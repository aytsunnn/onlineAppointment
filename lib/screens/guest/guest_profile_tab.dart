import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../core/theme/minimal_widgets.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';

class GuestProfileTab extends StatelessWidget {
  const GuestProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Профиль'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            // Аватар гостя
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline,
                size: 50,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            Text(
              'Гость',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              'Войдите или зарегистрируйтесь',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Кнопки входа и регистрации
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                child: const Text('Войти'),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RegisterScreen(),
                    ),
                  );
                },
                child: const Text('Зарегистрироваться'),
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            // Настройки
            MinimalCard(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.settings_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Настройки'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      _showSettingsDialog(context);
                    },
                  ),
                  Divider(
                    height: 1,
                    color: isDark
                        ? AppColors.darkTextSecondary.withOpacity(0.1)
                        : AppColors.lightTextSecondary.withOpacity(0.1),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                    ),
                    title: const Text('О приложении'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Информационные карточки
            MinimalCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Преимущества регистрации',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _buildBenefitItem(
                      context,
                      Icons.calendar_today,
                      'Онлайн-запись',
                      'Бронируйте услуги в любое время',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildBenefitItem(
                      context,
                      Icons.history,
                      'История записей',
                      'Отслеживайте все ваши визиты',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildBenefitItem(
                      context,
                      Icons.card_giftcard,
                      'Карта лояльности',
                      'Накапливайте бонусы и получайте скидки',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildBenefitItem(
                      context,
                      Icons.rate_review,
                      'Отзывы',
                      'Оставляйте отзывы о мастерах',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Настройки'),
        content: const Text('Настройки доступны после авторизации'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('О приложении'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Beauty Salon'),
            SizedBox(height: AppSpacing.sm),
            Text('Версия: 1.0.0'),
            SizedBox(height: AppSpacing.sm),
            Text('Приложение для онлайн-записи в салон красоты'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
