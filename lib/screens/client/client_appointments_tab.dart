import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../core/theme/minimal_widgets.dart';

class ClientAppointmentsTab extends StatefulWidget {
  const ClientAppointmentsTab({super.key});

  @override
  State<ClientAppointmentsTab> createState() => _ClientAppointmentsTabState();
}

class _ClientAppointmentsTabState extends State<ClientAppointmentsTab> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Мои записи'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 64,
                color: AppColors.primary.withOpacity(0.5),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'У вас пока нет записей',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Запишитесь на услугу на главной странице',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: 200,
                height: AppSizes.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Переключаемся на главную вкладку
                    DefaultTabController.of(context).animateTo(0);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Записаться'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
