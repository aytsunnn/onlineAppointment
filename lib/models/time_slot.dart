class TimeSlot {
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;
  final int? appointmentId;

  TimeSlot({
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    this.appointmentId,
  });

  String get timeRange {
    final start =
        '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
    final end =
        '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';
    return '$start - $end';
  }

  String get startTimeFormatted {
    return '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
  }

  Duration get duration {
    return endTime.difference(startTime);
  }

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      isAvailable: json['is_available'] ?? true,
      appointmentId: json['appointment_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'is_available': isAvailable,
      'appointment_id': appointmentId,
    };
  }

  // Генерация слотов для дня
  static List<TimeSlot> generateSlotsForDay({
    required DateTime date,
    required int startHour,
    required int endHour,
    required int slotDurationMinutes,
    List<DateTime>? bookedSlots,
  }) {
    final slots = <TimeSlot>[];

    DateTime currentSlotStart = DateTime(
      date.year,
      date.month,
      date.day,
      startHour,
      0,
    );

    final dayEnd = DateTime(
      date.year,
      date.month,
      date.day,
      endHour,
      0,
    );

    while (currentSlotStart.isBefore(dayEnd)) {
      final slotEnd =
          currentSlotStart.add(Duration(minutes: slotDurationMinutes));

      if (slotEnd.isAfter(dayEnd)) break;

      // Проверяем, занят ли слот
      bool isAvailable = true;
      if (bookedSlots != null) {
        for (var bookedTime in bookedSlots) {
          if (currentSlotStart.isAtSameMomentAs(bookedTime) ||
              (currentSlotStart.isBefore(bookedTime) &&
                  slotEnd.isAfter(bookedTime))) {
            isAvailable = false;
            break;
          }
        }
      }

      slots.add(TimeSlot(
        startTime: currentSlotStart,
        endTime: slotEnd,
        isAvailable: isAvailable,
      ));

      currentSlotStart = slotEnd;
    }

    return slots;
  }
}
