class ReviewModel {
  final int id;
  final int clientId;
  final int masterId;
  final int appointmentId;
  final int rating;
  final String? comment;
  final DateTime createdAt;
  final String? clientName;

  ReviewModel({
    required this.id,
    required this.clientId,
    required this.masterId,
    required this.appointmentId,
    required this.rating,
    this.comment,
    required this.createdAt,
    this.clientName,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['id'],
      clientId: json['client_id'],
      masterId: json['master_id'],
      appointmentId: json['appointment_id'],
      rating: json['rating'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
      clientName: json['client_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'master_id': masterId,
      'appointment_id': appointmentId,
      'rating': rating,
      'comment': comment,
    };
  }
}
