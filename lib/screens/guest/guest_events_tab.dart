import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../core/theme/minimal_widgets.dart';
import '../../models/event_model.dart';

class GuestEventsTab extends StatefulWidget {
  const GuestEventsTab({super.key});

  @override
  State<GuestEventsTab> createState() => _GuestEventsTabState();
}

class _GuestEventsTabState extends State<GuestEventsTab> {
  // Временные данные для демонстрации
  final List<EventModel> _mockEvents = [
    EventModel(
      id: 1,
      title: 'Скидка 20% на все услуги',
      description:
          'Только в эти выходные! Успейте записаться на любую процедуру со скидкой 20%.',
      type: 'promotion',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 3)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
    EventModel(
      id: 2,
      title: 'День открытых дверей',
      description:
          'Приглашаем вас на день открытых дверей! Бесплатные консультации, мастер-классы и подарки.',
      type: 'event',
      startDate: DateTime.now().add(const Duration(days: 7)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
    EventModel(
      id: 3,
      title: 'Новая услуга: SPA-уход',
      description:
          'Мы рады представить новую услугу - комплексный SPA-уход для лица и тела.',
      type: 'announcement',
      startDate: DateTime.now().subtract(const Duration(days: 2)),
      isActive: true,
      createdAt: DateTime.now(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Мероприятия и акции'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: _mockEvents.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 64,
                    color: AppColors.primary.withOpacity(0.5),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Мероприятий пока нет',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Следите за обновлениями',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _mockEvents.length,
              itemBuilder: (context, index) {
                final event = _mockEvents[index];
                return _buildEventCard(event, theme);
              },
            ),
    );
  }

  Widget _buildEventCard(EventModel event, ThemeData theme) {
    Color typeColor;
    IconData typeIcon;

    switch (event.type) {
      case 'promotion':
        typeColor = AppColors.success;
        typeIcon = Icons.local_offer;
        break;
      case 'event':
        typeColor = AppColors.primary;
        typeIcon = Icons.event;
        break;
      case 'announcement':
        typeColor = AppColors.info;
        typeIcon = Icons.campaign;
        break;
      default:
        typeColor = AppColors.primary;
        typeIcon = Icons.info;
    }

    return MinimalCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Изображение (заглушка)
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.md),
              ),
            ),
            child: Center(
              child: Icon(
                typeIcon,
                size: 64,
                color: typeColor,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Тип события
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    event.typeLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: typeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                // Заголовок
                Text(
                  event.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                // Описание
                Text(
                  event.description,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: AppSpacing.md),

                // Даты
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      _formatDate(event.startDate),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (event.endDate != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '—',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        _formatDate(event.endDate!),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),

                // Статус истечения
                if (event.endDate != null && event.isExpired) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Акция завершена',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'янв',
      'фев',
      'мар',
      'апр',
      'май',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
