import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/service_model.dart';
import '../../models/user_model.dart';
import '../../models/appointment_model.dart';
import '../../services/appointment_service.dart';
import '../../providers/auth_provider.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final ServiceModel service;
  final UserModel master;
  final DateTime date;
  final String timeSlot;

  const BookingConfirmationScreen({
    super.key,
    required this.service,
    required this.master,
    required this.date,
    required this.timeSlot,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  final _appointmentService = AppointmentService();
  final _notesController = TextEditingController();
  bool _isLoading = false;
  bool _agreedToTerms = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _createAppointment() async {
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Необходимо согласиться с условиями'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = context.read<AuthProvider>();
      final token = authProvider.token;

      if (token == null) {
        throw Exception('Необходима авторизация');
      }

      // Парсим время из слота
      final timeParts = widget.timeSlot.split(':');
      final appointmentDateTime = DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      await _appointmentService.createAppointment(
        token: token,
        serviceId: widget.service.id,
        masterId: widget.master.id,
        appointmentDate: appointmentDateTime,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        // Показываем успешное сообщение
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 32),
                const SizedBox(width: 12),
                const Text('Успешно!'),
              ],
            ),
            content: const Text(
              'Ваша запись успешно создана. Мы отправим вам напоминание за 2 часа до начала.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  // Возвращаемся на главный экран
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Отлично'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка создания записи: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('d MMMM yyyy, EEEE', 'ru');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Подтверждение записи'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок
            const Text(
              'Проверьте детали записи',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Карточка с деталями
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildDetailRow(
                      icon: Icons.spa,
                      label: 'Услуга',
                      value: widget.service.name,
                      color: Colors.pink,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.person,
                      label: 'Мастер',
                      value: widget.master.name,
                      color: Colors.purple,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.calendar_today,
                      label: 'Дата',
                      value: dateFormat.format(widget.date),
                      color: Colors.blue,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.access_time,
                      label: 'Время',
                      value: widget.timeSlot,
                      color: Colors.orange,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.timer,
                      label: 'Длительность',
                      value: '${widget.service.durationMinutes} минут',
                      color: Colors.teal,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      icon: Icons.attach_money,
                      label: 'Стоимость',
                      value: '${widget.service.price.toStringAsFixed(0)} ₽',
                      color: Colors.green,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Комментарий
            const Text(
              'Комментарий (необязательно)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Добавьте пожелания или особые требования...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 24),
            // Согласие с условиями
            Card(
              color: Colors.blue.shade50,
              child: CheckboxListTile(
                value: _agreedToTerms,
                onChanged: (value) {
                  setState(() {
                    _agreedToTerms = value ?? false;
                  });
                },
                title: const Text(
                  'Я согласен с условиями записи',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Отмена возможна не позднее чем за 2 часа до начала процедуры',
                  style: TextStyle(fontSize: 12),
                ),
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: Colors.pink,
              ),
            ),
            const SizedBox(height: 24),
            // Информационное сообщение
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.green.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Мы отправим вам напоминание за 2 часа до начала процедуры',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green.shade900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
            onPressed: _isLoading ? null : _createAppointment,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: Colors.grey.shade300,
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Подтвердить запись',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
