import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../core/theme/minimal_widgets.dart';
import '../../providers/auth_provider.dart';
import '../master/master_admin_panel.dart';

class MasterProfileTab extends StatelessWidget {
  const MasterProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.user;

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
            // Аватар и информация о пользователе
            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              backgroundImage:
                  user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
              child: user?.photoUrl == null
                  ? Icon(
                      Icons.person,
                      size: 50,
                      color: AppColors.primary,
                    )
                  : null,
            ),

            const SizedBox(height: AppSpacing.md),

            Text(
              user?.name ?? 'Мастер',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: AppSpacing.xs),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                'Мастер',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              user?.email ?? '',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
            ),

            if (user?.phone != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                user!.phone!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xl),

            // Кнопка админ-панели
            SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MasterAdminPanel(),
                    ),
                  );
                },
                icon: const Icon(Icons.dashboard),
                label: const Text('Панель управления'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Основные разделы
            MinimalCard(
              child: Column(
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.edit_outlined,
                    title: 'Редактировать профиль',
                    onTap: () {
                      _showComingSoonDialog(context, 'Редактирование профиля');
                    },
                  ),
                  _buildDivider(isDark),
                  _buildMenuItem(
                    context,
                    icon: Icons.rate_review_outlined,
                    title: 'Мои отзывы',
                    onTap: () {
                      _showComingSoonDialog(context, 'Мои отзывы');
                    },
                  ),
                  _buildDivider(isDark),
                  _buildMenuItem(
                    context,
                    icon: Icons.bar_chart,
                    title: 'Статистика',
                    onTap: () {
                      _showComingSoonDialog(context, 'Статистика');
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Настройки
            MinimalCard(
              child: Column(
                children: [
                  _buildMenuItem(
                    context,
                    icon: Icons.notifications_outlined,
                    title: 'Уведомления',
                    onTap: () {
                      _showComingSoonDialog(context, 'Настройки уведомлений');
                    },
                  ),
                  _buildDivider(isDark),
                  _buildMenuItem(
                    context,
                    icon: Icons.settings_outlined,
                    title: 'Настройки',
                    onTap: () {
                      _showComingSoonDialog(context, 'Настройки');
                    },
                  ),
                  _buildDivider(isDark),
                  _buildMenuItem(
                    context,
                    icon: Icons.info_outline,
                    title: 'О приложении',
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Выход
            MinimalCard(
              child: _buildMenuItem(
                context,
                icon: Icons.logout,
                title: 'Выйти',
                iconColor: AppColors.error,
                textColor: AppColors.error,
                onTap: () {
                  _showLogoutDialog(context);
                },
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Widget? trailing,
    Color? iconColor,
    Color? textColor,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? AppColors.primary,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: textColor,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark
          ? AppColors.darkTextSecondary.withOpacity(0.1)
          : AppColors.lightTextSecondary.withOpacity(0.1),
    );
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Скоро'),
        content: Text('$feature будет доступен в следующей версии'),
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

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выход'),
        content: const Text('Вы уверены, что хотите выйти?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().signOut();
            },
            child: Text(
              'Выйти',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
