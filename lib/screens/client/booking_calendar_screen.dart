import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/service_model.dart';
import '../../models/user_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../core/theme/glass_widgets.dart';
import 'booking_confirmation_screen.dart';

class BookingCalendarScreen extends StatefulWidget {
  final ServiceModel service;
  final UserModel master;

  const BookingCalendarScreen({
    super.key,
    required this.service,
    required this.master,
  });

  @override
  State<BookingCalendarScreen> createState() => _BookingCalendarScreenState();
}

class _BookingCalendarScreenState extends State<BookingCalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTimeSlot;
  bool _isLoading = false;

  // Генерация доступных дат (14 дней вперед)
  List<DateTime> _generateAvailableDates() {
    final List<DateTime> dates = [];
    final now = DateTime.now();
    for (int i = 0; i < 14; i++) {
      dates.add(now.add(Duration(days: i)));
    }
    return dates;
  }

  // Генерация временных слотов (с 9:00 до 20:00, каждые 30 минут)
  List<String> _generateTimeSlots() {
    final List<String> slots = [];
    final startHour = 9;
    final endHour = 20;

    for (int hour = startHour; hour < endHour; hour++) {
      slots.add('${hour.toString().padLeft(2, '0')}:00');
      slots.add('${hour.toString().padLeft(2, '0')}:30');
    }
    return slots;
  }

  // Проверка, занят ли слот (заглушка - в реальности нужен API)
  bool _isSlotBooked(String slot) {
    // Имитация занятых слотов
    final bookedSlots = ['10:00', '11:30', '14:00', '16:30'];
    return bookedSlots.contains(slot);
  }

  // Проверка, прошло ли время слота
  bool _isSlotPast(String slot) {
    final now = DateTime.now();
    final selectedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );

    // Если выбранная дата не сегодня, слот не в прошлом
    if (!_isSameDay(selectedDate, now)) {
      return selectedDate.isBefore(now);
    }

    // Парсим время слота
    final parts = slot.split(':');
    final slotHour = int.parse(parts[0]);
    final slotMinute = int.parse(parts[1]);

    final slotTime = DateTime(
      now.year,
      now.month,
      now.day,
      slotHour,
      slotMinute,
    );

    return slotTime.isBefore(now);
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final availableDates = _generateAvailableDates();
    final timeSlots = _generateTimeSlots();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Выбор даты и времени'),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.brightness == Brightness.light
                  ? AppColors.lightBackground
                  : AppColors.darkBackground,
              theme.brightness == Brightness.light
                  ? AppColors.primary.withOpacity(0.05)
                  : AppColors.primary.withOpacity(0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Информация об услуге и мастере
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: GlassContainer(
                  blur: 10,
                  opacity: 0.15,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Center(
                          child: Text(
                            widget.master.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.service.name,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Мастер: ${widget.master.name}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${widget.service.price.toStringAsFixed(0)} ₽ • ${widget.service.durationMinutes} мин',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Выбор даты (горизонтальный календарь)
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  itemCount: availableDates.length,
                  itemBuilder: (context, index) {
                    final date = availableDates[index];
                    final isSelected = _isSameDay(date, _selectedDate);
                    final isToday = _isSameDay(date, DateTime.now());

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDate = date;
                          _selectedTimeSlot = null;
                        });
                      },
                      child: Container(
                        width: 70,
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        decoration: BoxDecoration(
                          gradient:
                              isSelected ? AppColors.primaryGradient : null,
                          color: isSelected
                              ? null
                              : isToday
                                  ? AppColors.primary.withOpacity(0.1)
                                  : theme.brightness == Brightness.light
                                      ? Colors.white.withOpacity(0.7)
                                      : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: isSelected
                                ? Colors.white.withOpacity(0.3)
                                : isToday
                                    ? AppColors.primary.withOpacity(0.3)
                                    : theme.dividerColor,
                            width: 1.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              DateFormat('EEE', 'ru').format(date),
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white
                                    : theme.textTheme.bodySmall?.color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('d').format(date),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : theme.textTheme.titleLarge?.color,
                              ),
                            ),
                            Text(
                              DateFormat('MMM', 'ru').format(date),
                              style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? Colors.white
                                    : theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Заголовок слотов
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Text(
                      'Доступное время',
                      style: theme.textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('d MMMM', 'ru').format(_selectedDate),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              // Сетка временных слотов
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 1.5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: timeSlots.length,
                        itemBuilder: (context, index) {
                          final slot = timeSlots[index];
                          final isBooked = _isSlotBooked(slot);
                          final isPast = _isSlotPast(slot);
                          final isSelected = slot == _selectedTimeSlot;
                          final isDisabled = isBooked || isPast;

                          return GestureDetector(
                            onTap: isDisabled
                                ? null
                                : () {
                                    setState(() {
                                      _selectedTimeSlot = slot;
                                    });
                                  },
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? AppColors.primaryGradient
                                    : null,
                                color: isDisabled
                                    ? theme.disabledColor.withOpacity(0.1)
                                    : isSelected
                                        ? null
                                        : theme.brightness == Brightness.light
                                            ? Colors.white.withOpacity(0.7)
                                            : Colors.white.withOpacity(0.05),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                border: Border.all(
                                  color: isDisabled
                                      ? theme.disabledColor.withOpacity(0.3)
                                      : isSelected
                                          ? Colors.white.withOpacity(0.3)
                                          : theme.dividerColor,
                                  width: 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppColors.primary
                                              .withOpacity(0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Text(
                                      slot,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                        color: isDisabled
                                            ? theme.disabledColor
                                            : isSelected
                                                ? Colors.white
                                                : theme
                                                    .textTheme.bodyLarge?.color,
                                      ),
                                    ),
                                  ),
                                  if (isBooked)
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: Icon(
                                        Icons.lock,
                                        size: 12,
                                        color: theme.disabledColor,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Легенда
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: GlassContainer(
                  blur: 10,
                  opacity: 0.1,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildLegendItem(
                        theme.brightness == Brightness.light
                            ? Colors.white.withOpacity(0.7)
                            : Colors.white.withOpacity(0.05),
                        'Доступно',
                        theme.dividerColor,
                      ),
                      _buildLegendItem(
                        AppColors.primary,
                        'Выбрано',
                        AppColors.primary,
                      ),
                      _buildLegendItem(
                        theme.disabledColor.withOpacity(0.1),
                        'Занято',
                        theme.disabledColor.withOpacity(0.3),
                      ),
                    ],
                  ),
                ),
              ),

              // Кнопка продолжить
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SizedBox(
                  width: double.infinity,
                  height: AppSizes.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _selectedTimeSlot == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BookingConfirmationScreen(
                                  service: widget.service,
                                  master: widget.master,
                                  date: _selectedDate,
                                  timeSlot: _selectedTimeSlot!,
                                ),
                              ),
                            );
                          },
                    child: Text(
                      _selectedTimeSlot == null
                          ? 'Выберите время'
                          : 'Продолжить',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, Color borderColor) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: borderColor, width: 1.5),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
