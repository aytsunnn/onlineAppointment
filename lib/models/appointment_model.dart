class AppointmentModel {
  final int id;
  final int clientId;
  final int masterId;
  final int serviceId;
  final DateTime appointmentDate;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Additional fields from joins
  final String? serviceName;
  final double? servicePrice;
  final int? serviceDuration;
  final String? masterName;
  final String? masterPhone;
  final String? clientName;
  final String? clientPhone;

  AppointmentModel({
    required this.id,
    required this.clientId,
    required this.masterId,
    required this.serviceId,
    required this.appointmentDate,
    required this.status,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.serviceName,
    this.servicePrice,
    this.serviceDuration,
    this.masterName,
    this.masterPhone,
    this.clientName,
    this.clientPhone,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'],
      clientId: json['client_id'],
      masterId: json['master_id'],
      serviceId: json['service_id'],
      appointmentDate: DateTime.parse(json['appointment_date']),
      status: json['status'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      serviceName: json['service_name'],
      servicePrice:
          json['price'] != null ? double.parse(json['price'].toString()) : null,
      serviceDuration: json['duration_minutes'],
      masterName: json['master_name'],
      masterPhone: json['master_phone'],
      clientName: json['client_name'],
      clientPhone: json['client_phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'master_id': masterId,
      'service_id': serviceId,
      'appointment_date': appointmentDate.toIso8601String(),
      'notes': notes,
    };
  }
}
