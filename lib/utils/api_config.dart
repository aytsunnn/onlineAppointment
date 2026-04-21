class ApiConfig {
  static const String baseUrl = 'http://localhost:3000/api';

  // Auth endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';

  // User endpoints
  static const String currentUser = '$baseUrl/users/me';
  static const String masters = '$baseUrl/users/masters';

  // Service endpoints
  static const String services = '$baseUrl/services';
  static String serviceById(int id) => '$baseUrl/services/$id';

  // Appointment endpoints
  static const String myAppointments = '$baseUrl/appointments/my';
  static const String appointments = '$baseUrl/appointments';
  static String appointmentStatus(int id) => '$baseUrl/appointments/$id/status';
  static String cancelAppointment(int id) => '$baseUrl/appointments/$id';

  // Review endpoints
  static String reviewsByMaster(int masterId) =>
      '$baseUrl/reviews/master/$masterId';
  static String masterRating(int masterId) =>
      '$baseUrl/reviews/master/$masterId/rating';
  static const String reviews = '$baseUrl/reviews';
}
