import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/glass_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../admin/admin_home_screen.dart';
import '../master/master_home_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().user;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          // Аватар и основная информация
          GlassContainer(
            blur: 10,
            opacity: 0.15,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                // Аватар
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.primaryGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: user.photoUrl != null
                      ? ClipOval(
                          child: Image.network(
                            user.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Text(
                                  user.name.substring(0, 1).toUpperCase(),
                                  style:
                                      theme.textTheme.headlineLarge?.copyWith(
                                    color: Colors.white,
                                    fontSize: 40,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : Center(
                          child: Text(
                            user.name.substring(0, 1).toUpperCase(),
                            style: theme.textTheme.headlineLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 40,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Имя
                Text(
                  user.name,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),

                // Email
                Text(
                  user.email,
                  style: theme.textTheme.bodyMedium,
                ),

                if (user.phone != null && user.phone!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    user.phone!,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Роль
          GlassContainer(
            blur: 10,
            opacity: 0.15,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    Icons.badge_outlined,
                    color: AppColors.primary,
                    size: AppSizes.iconMd,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Роль',
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        _getRoleName(user.role),
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Панель управления (для админа и мастера)
          if (user.role == 'admin' || user.role == 'master') ...[
            GlassContainer(
              blur: 10,
              opacity: 0.15,
              child: _buildMenuItem(
                context,
                icon: user.role == 'admin'
                    ? Icons.admin_panel_settings_outlined
                    : Icons.work_outline,
                title: user.role == 'admin' ? 'Админ-панель' : 'Панель мастера',
                iconColor: AppColors.primary,
                textColor: AppColors.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => user.role == 'admin'
                          ? const AdminHomeScreen()
                          : const MasterHomeScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // Настройки
          GlassContainer(
            blur: 10,
            opacity: 0.15,
            child: Column(
              children: [
                _buildMenuItem(
                  context,
                  icon: Icons.person_outline,
                  title: 'Редактировать профиль',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('В разработке')),
                    );
                  },
                ),
                Divider(
                  height: 1,
                  color: theme.dividerColor.withOpacity(0.1),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.notifications_outlined,
                  title: 'Уведомления',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('В разработке')),
                    );
                  },
                ),
                Divider(
                  height: 1,
                  color: theme.dividerColor.withOpacity(0.1),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.history_outlined,
                  title: 'История записей',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('В разработке')),
                    );
                  },
                ),
                Divider(
                  height: 1,
                  color: theme.dividerColor.withOpacity(0.1),
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.favorite_outline,
                  title: 'Избранное',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('В разработке')),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Выход
          GlassContainer(
            blur: 10,
            opacity: 0.15,
            child: _buildMenuItem(
              context,
              icon: Icons.logout_outlined,
              title: 'Выйти',
              iconColor: AppColors.error,
              textColor: AppColors.error,
              onTap: () {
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
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          context.read<AuthProvider>().signOut();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                        child: const Text('Выйти'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Версия
          Text(
            'Версия 1.0.0',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                icon,
                color: iconColor ?? theme.iconTheme.color,
                size: AppSizes.iconMd,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: textColor,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.iconTheme.color?.withOpacity(0.5),
                size: AppSizes.iconMd,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRoleName(String role) {
    switch (role) {
      case 'client':
        return 'Клиент';
      case 'master':
        return 'Мастер';
      case 'admin':
        return 'Администратор';
      default:
        return 'Пользователь';
    }
  }
}
