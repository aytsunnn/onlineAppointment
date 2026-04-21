import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/service_model.dart';
import '../../models/user_model.dart';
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
    final availableDates = _generateAvailableDates();
    final timeSlots = _generateTimeSlots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Выбор даты и времени'),
      ),
      body: Column(
        children: [
          // Информация об услуге и мастере
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.pink.shade50,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.pink.shade100,
                  child: Text(
                    widget.master.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.pink,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.service.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Мастер: ${widget.master.name}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.service.price.toStringAsFixed(0)} ₽ • ${widget.service.durationMinutes} мин',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.pink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Выбор даты (горизонтальный календарь)
          Container(
            height: 100,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: availableDates.length,
              itemBuilder: (context, index) {
                final date = availableDates[index];
                final isSelected = _isSameDay(date, _selectedDate);
                final isToday = _isSameDay(date, DateTime.now());

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                      _selectedTimeSlot = null; // Сброс выбранного времени
                    });
                  },
                  child: Container(
                    width: 70,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.pink
                          : isToday
                              ? Colors.pink.shade50
                              : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Colors.pink
                            : isToday
                                ? Colors.pink.shade200
                                : Colors.grey.shade300,
                        width: 2,
                      ),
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
                                : Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('d').format(date),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                        ),
                        Text(
                          DateFormat('MMM', 'ru').format(date),
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? Colors.white
                                : Colors.grey.shade600,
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
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'Доступное время',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('d MMMM', 'ru').format(_selectedDate),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          // Сетка временных слотов
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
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
                            color: isDisabled
                                ? Colors.grey.shade200
                                : isSelected
                                    ? Colors.pink
                                    : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDisabled
                                  ? Colors.grey.shade300
                                  : isSelected
                                      ? Colors.pink
                                      : Colors.grey.shade400,
                              width: 1.5,
                            ),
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
                                        : FontWeight.normal,
                                    color: isDisabled
                                        ? Colors.grey.shade400
                                        : isSelected
                                            ? Colors.white
                                            : Colors.black,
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
                                    color: Colors.grey.shade400,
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
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegendItem(
                    Colors.white, 'Доступно', Colors.grey.shade400),
                _buildLegendItem(Colors.pink, 'Выбрано', Colors.pink),
                _buildLegendItem(
                    Colors.grey.shade200, 'Занято', Colors.grey.shade300),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade300,
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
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
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: Text(
              _selectedTimeSlot == null ? 'Выберите время' : 'Продолжить',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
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
