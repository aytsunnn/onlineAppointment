import '../models/time_slot.dart';
import '../models/appointment_model.dart';

class ScheduleService {
  // Рабочие часы салона (можно будет загружать с сервера)
  static const int workStartHour = 9;
  static const int workEndHour = 20;
  static const int slotDurationMinutes = 30;

  // Генерация доступных слотов для мастера на конкретную дату
  Future<List<TimeSlot>> getAvailableSlots({
    required int masterId,
    required DateTime date,
    required int serviceDurationMinutes,
  }) async {
    try {
      // TODO: В будущем загружать занятые слоты с сервера
      // final bookedAppointments = await _getBookedAppointments(masterId, date);

      // Пока генерируем слоты без учета занятости
      final slots = TimeSlot.generateSlotsForDay(
        date: date,
        startHour: workStartHour,
        endHour: workEndHour,
        slotDurationMinutes: slotDurationMinutes,
        bookedSlots: null, // TODO: передать занятые слоты
      );

      // Фильтруем слоты, которые уже прошли (для сегодняшнего дня)
      final now = DateTime.now();
      final availableSlots = slots.where((slot) {
        if (date.year == now.year &&
            date.month == now.month &&
            date.day == now.day) {
          return slot.startTime.isAfter(now);
        }
        return true;
      }).toList();

      return availableSlots;
    } catch (e) {
      throw Exception('Ошибка загрузки доступных слотов: $e');
    }
  }

  // Проверка доступности конкретного слота
  Future<bool> isSlotAvailable({
    required int masterId,
    required DateTime slotTime,
  }) async {
    try {
      // TODO: Проверить на сервере, свободен ли слот
      return true;
    } catch (e) {
      return false;
    }
  }

  // Получение занятых слотов для мастера на дату
  Future<List<DateTime>> _getBookedAppointments(
    int masterId,
    DateTime date,
  ) async {
    try {
      // TODO: Загрузить с сервера записи мастера на эту дату
      // final appointments = await AppointmentService().getMasterAppointments(
      //   masterId: masterId,
      //   date: date,
      // );
      // return appointments.map((a) => a.appointmentDate).toList();

      return [];
    } catch (e) {
      return [];
    }
  }

  // Получение ближайших доступных дат (следующие 14 дней)
  List<DateTime> getAvailableDates() {
    final dates = <DateTime>[];
    final now = DateTime.now();

    for (int i = 0; i < 14; i++) {
      final date =
          DateTime(now.year, now.month, now.day).add(Duration(days: i));

      // Пропускаем воскресенье (день недели 7)
      if (date.weekday != DateTime.sunday) {
        dates.add(date);
      }
    }

    return dates;
  }

  // Проверка, является ли день рабочим
  bool isWorkingDay(DateTime date) {
    // Воскресенье - выходной
    return date.weekday != DateTime.sunday;
  }

  // Получение рабочих часов для конкретного дня
  Map<String, int> getWorkingHours(DateTime date) {
    if (date.weekday == DateTime.saturday) {
      // Суббота: 10:00 - 18:00
      return {'start': 10, 'end': 18};
    } else {
      // Будни: 09:00 - 20:00
      return {'start': workStartHour, 'end': workEndHour};
    }
  }

  // Форматирование даты для отображения
  String formatDate(DateTime date) {
    final months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря'
    ];

    final weekdays = [
      'Понедельник',
      'Вторник',
      'Среда',
      'Четверг',
      'Пятница',
      'Суббота',
      'Воскресенье'
    ];

    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }

  // Короткое форматирование даты
  String formatDateShort(DateTime date) {
    final months = [
      'янв',
      'фев',
      'мар',
      'апр',
      'мая',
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
