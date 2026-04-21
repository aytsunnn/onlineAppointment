import 'dart:io';

class ApiConfig {
  // ВАЖНО: Измените это значение в зависимости от вашего устройства
  // true - для реального устройства (используется IP компьютера)
  // false - для эмулятора (используется 10.0.2.2)
  static const bool _useRealDevice = true;

  // IP-адрес компьютера в локальной сети для реального устройства
  static const String _localIp = '192.168.1.136';

  // Автоматически определяем правильный адрес
  static String get baseUrl {
    if (Platform.isAndroid) {
      if (_useRealDevice) {
        // Для реального устройства используем IP компьютера
        return 'http://$_localIp:3000/api';
      } else {
        // Для эмулятора используем специальный адрес
        return 'http://10.0.2.2:3000/api';
      }
    } else {
      return 'http://localhost:3000/api'; // iOS симулятор и веб
    }
  }

  // Auth endpoints
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';

  // User endpoints
  static String get currentUser => '$baseUrl/users/me';
  static String get masters => '$baseUrl/users/masters';

  // Service endpoints
  static String get services => '$baseUrl/services';
  static String serviceById(int id) => '$baseUrl/services/$id';

  // Appointment endpoints
  static String get myAppointments => '$baseUrl/appointments/my';
  static String get appointments => '$baseUrl/appointments';
  static String appointmentStatus(int id) => '$baseUrl/appointments/$id/status';
  static String cancelAppointment(int id) => '$baseUrl/appointments/$id';

  // Review endpoints
  static String reviewsByMaster(int masterId) =>
      '$baseUrl/reviews/master/$masterId';
  static String masterRating(int masterId) =>
      '$baseUrl/reviews/master/$masterId/rating';
  static String get reviews => '$baseUrl/reviews';
}
