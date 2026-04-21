import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_constants.dart';
import '../core/theme/glass_widgets.dart';

/// Карточка услуги с glassmorphism эффектом
class ServiceCard extends StatelessWidget {
  final String title;
  final String? description;
  final double price;
  final int durationMinutes;
  final String? imageUrl;
  final VoidCallback? onTap;
  final bool isActive;

  const ServiceCard({
    super.key,
    required this.title,
    this.description,
    required this.price,
    required this.durationMinutes,
    this.imageUrl,
    this.onTap,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      onTap: isActive ? onTap : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Изображение
          if (imageUrl != null)
            ClipRRect(
              borderRadius: AppRadius.imageRadius,
              child: Image.network(
                imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 160,
                    color: theme.colorScheme.surface,
                    child: Icon(
                      Icons.image_not_supported,
                      size: AppSizes.iconXl,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 160,
                    color: theme.colorScheme.surface,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),

          if (imageUrl != null) const SizedBox(height: AppSpacing.md),

          // Название
          Text(
            title,
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          // Описание
          if (description != null && description!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              description!,
              style: theme.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // Цена и длительность
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Цена
              Text(
                '${price.toStringAsFixed(0)} ₽',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),

              // Длительность
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: AppSizes.iconSm,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '$durationMinutes мин',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ),

          // Неактивная услуга
          if (!isActive) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(
                'Недоступно',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Карточка записи с glassmorphism эффектом
class AppointmentCard extends StatelessWidget {
  final String serviceName;
  final String masterName;
  final DateTime appointmentDate;
  final String status;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;

  const AppointmentCard({
    super.key,
    required this.serviceName,
    required this.masterName,
    required this.appointmentDate,
    required this.status,
    this.onTap,
    this.onCancel,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      case 'completed':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }

  String _getStatusText() {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'Подтверждено';
      case 'pending':
        return 'В обработке';
      case 'cancelled':
        return 'Отменено';
      case 'completed':
        return 'Завершено';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок и статус
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  serviceName,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: _getStatusColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  _getStatusText(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Мастер
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: AppSizes.iconSm,
                color: theme.textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                masterName,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          // Дата и время
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: AppSizes.iconSm,
                color: theme.textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${appointmentDate.day}.${appointmentDate.month.toString().padLeft(2, '0')}.${appointmentDate.year}',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(width: AppSpacing.md),
              Icon(
                Icons.access_time,
                size: AppSizes.iconSm,
                color: theme.textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '${appointmentDate.hour.toString().padLeft(2, '0')}:${appointmentDate.minute.toString().padLeft(2, '0')}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),

          // Кнопка отмены
          if (onCancel != null &&
              status.toLowerCase() != 'cancelled' &&
              status.toLowerCase() != 'completed') ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error, width: 2),
                ),
                child: const Text('Отменить запись'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Пустое состояние
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionText;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: theme.textTheme.bodySmall?.color,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Состояние загрузки (скелетон)
class LoadingSkeleton extends StatelessWidget {
  final int itemCount;

  const LoadingSkeleton({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shimmerColor = theme.brightness == Brightness.light
        ? Colors.grey.shade200
        : Colors.grey.shade800;

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: shimmerColor,
                    borderRadius: AppRadius.imageRadius,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  height: 20,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: shimmerColor,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  height: 16,
                  width: 200,
                  decoration: BoxDecoration(
                    color: shimmerColor,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Состояние ошибки
class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Произошла ошибка',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
