class EventModel {
  final int id;
  final String title;
  final String description;
  final String? imageUrl;
  final DateTime startDate;
  final DateTime? endDate;
  final String type; // 'promotion', 'event', 'announcement'
  final bool isActive;
  final DateTime createdAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.startDate,
    this.endDate,
    required this.type,
    required this.isActive,
    required this.createdAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      imageUrl: json['image_url'],
      startDate: DateTime.parse(json['start_date']),
      endDate:
          json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      type: json['type'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'type': type,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isExpired {
    if (endDate == null) return false;
    return DateTime.now().isAfter(endDate!);
  }

  String get typeLabel {
    switch (type) {
      case 'promotion':
        return 'Акция';
      case 'event':
        return 'Мероприятие';
      case 'announcement':
        return 'Объявление';
      default:
        return 'Новость';
    }
  }
}
