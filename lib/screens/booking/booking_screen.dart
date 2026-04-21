import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_constants.dart';
import '../../core/theme/minimal_widgets.dart';
import '../../models/service_model.dart';
import '../../models/user_model.dart';
import '../../models/time_slot.dart';
import '../../services/service_service.dart';
import '../../services/user_service.dart';
import '../../services/schedule_service.dart';
import '../../services/appointment_service.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';

class BookingScreen extends StatefulWidget {
  final ServiceModel? preSelectedService;
  final UserModel? preSelectedMaster;

  const BookingScreen({
    super.key,
    this.preSelectedService,
    this.preSelectedMaster,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _currentStep = 0;

  ServiceModel? _selectedService;
  UserModel? _selectedMaster;
  DateTime? _selectedDate;
  TimeSlot? _selectedTimeSlot;

  final ServiceService _serviceService = ServiceService();
  final UserService _userService = UserService();
  final ScheduleService _scheduleService = ScheduleService();
  final AppointmentService _appointmentService = AppointmentService();

  List<ServiceModel> _services = [];
  List<UserModel> _masters = [];
  List<DateTime> _availableDates = [];
  List<TimeSlot> _availableSlots = [];

  bool _isLoading = false;
  bool _isBooking = false;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.preSelectedService;
    _selectedMaster = widget.preSelectedMaster;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      final services = await _serviceService.getServices();
      final masters = await _userService.getMasters();
      final dates = _scheduleService.getAvailableDates();

      setState(() {
        _services = services;
        _masters = masters;
        _availableDates = dates;
        _isLoading = false;
      });

      // Если услуга предвыбрана, переходим к выбору мастера
      if (_selectedService != null) {
        setState(() => _currentStep = 1);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки данных: $e')),
        );
      }
    }
  }

  Future<void> _loadAvailableSlots() async {
    if (_selectedMaster == null ||
        _selectedDate == null ||
        _selectedService == null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final slots = await _scheduleService.getAvailableSlots(
        masterId: _selectedMaster!.id,
        date: _selectedDate!,
        serviceDurationMinutes: _selectedService!.durationMinutes,
      );

      setState(() {
        _availableSlots = slots;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки слотов: $e')),
        );
      }
    }
  }

  Future<void> _confirmBooking() async {
    // Проверяем авторизацию
    final authProvider = context.read<AuthProvider>();
    if (authProvider.user == null) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );

      if (result == null && authProvider.user == null) {
        return;
      }
    }

    if (_selectedService == null ||
        _selectedMaster == null ||
        _selectedDate == null ||
        _selectedTimeSlot == null) {
      return;
    }

    setState(() => _isBooking = true);

    try {
      // Формируем дату и время записи
      final appointmentDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTimeSlot!.startTime.hour,
        _selectedTimeSlot!.startTime.minute,
      );

      // TODO: Отправить запрос на сервер для создания записи
      // await _appointmentService.createAppointment(
      //   serviceId: _selectedService!.id,
      //   masterId: _selectedMaster!.id,
      //   appointmentDate: appointmentDateTime,
      // );

      // Имитация задержки
      await Future.delayed(const Duration(seconds: 1));

      setState(() => _isBooking = false);

      if (mounted) {
        // Показываем успешное сообщение
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Запись успешно создана!'),
            backgroundColor: Colors.green,
          ),
        );

        // Возвращаемся назад
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isBooking = false);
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Запись на услугу'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Индикатор шагов
                _buildStepIndicator(),

                // Контент текущего шага
                Expanded(
                  child: _buildStepContent(),
                ),

                // Кнопки навигации
                _buildNavigationButtons(),
              ],
            ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          _buildStepCircle(0, 'Услуга'),
          _buildStepLine(0),
          _buildStepCircle(1, 'Мастер'),
          _buildStepLine(1),
          _buildStepCircle(2, 'Дата'),
          _buildStepLine(2),
          _buildStepCircle(3, 'Время'),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int step, String label) {
    final isActive = _currentStep == step;
    final isCompleted = _currentStep > step;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isCompleted || isActive
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : Text(
                      '${step + 1}',
                      style: TextStyle(
                        color: isActive ? Colors.white : AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isActive ? AppColors.primary : null,
                  fontWeight: isActive ? FontWeight.w600 : null,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(int step) {
    final isCompleted = _currentStep > step;

    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 24),
        color: isCompleted
            ? AppColors.primary
            : AppColors.primary.withOpacity(0.2),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildServiceSelection();
      case 1:
        return _buildMasterSelection();
      case 2:
        return _buildDateSelection();
      case 3:
        return _buildTimeSelection();
      default:
        return const SizedBox();
    }
  }

  Widget _buildServiceSelection() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _services.length,
      itemBuilder: (context, index) {
        final service = _services[index];
        final isSelected = _selectedService?.id == service.id;

        return MinimalCard(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: ListTile(
            selected: isSelected,
            selectedTileColor: AppColors.primary.withOpacity(0.1),
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                Icons.spa,
                color: isSelected ? Colors.white : AppColors.primary,
              ),
            ),
            title: Text(
              service.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xs),
                if (service.description != null)
                  Text(
                    service.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16),
                    const SizedBox(width: AppSpacing.xs),
                    Text('${service.durationMinutes} мин'),
                    const SizedBox(width: AppSpacing.md),
                    Icon(Icons.attach_money, size: 16),
                    Text('${service.price.toStringAsFixed(0)} ₽'),
                  ],
                ),
              ],
            ),
            trailing: isSelected
                ? Icon(Icons.check_circle, color: AppColors.primary)
                : null,
            onTap: () {
              setState(() {
                _selectedService = service;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildMasterSelection() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _masters.length,
      itemBuilder: (context, index) {
        final master = _masters[index];
        final isSelected = _selectedMaster?.id == master.id;

        return MinimalCard(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: ListTile(
            selected: isSelected,
            selectedTileColor: AppColors.primary.withOpacity(0.1),
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: isSelected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.1),
              backgroundImage: master.photoUrl != null
                  ? NetworkImage(master.photoUrl!)
                  : null,
              child: master.photoUrl == null
                  ? Icon(
                      Icons.person,
                      color: isSelected ? Colors.white : AppColors.primary,
                      size: 28,
                    )
                  : null,
            ),
            title: Text(
              master.name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
            ),
            subtitle: master.phone != null ? Text(master.phone!) : null,
            trailing: isSelected
                ? Icon(Icons.check_circle, color: AppColors.primary)
                : null,
            onTap: () {
              setState(() {
                _selectedMaster = master;
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildDateSelection() {
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
      ),
      itemCount: _availableDates.length,
      itemBuilder: (context, index) {
        final date = _availableDates[index];
        final isSelected = _selectedDate != null &&
            _selectedDate!.year == date.year &&
            _selectedDate!.month == date.month &&
            _selectedDate!.day == date.day;

        final isToday = DateTime.now().year == date.year &&
            DateTime.now().month == date.month &&
            DateTime.now().day == date.day;

        return MinimalCard(
          child: InkWell(
            onTap: () {
              setState(() {
                _selectedDate = date;
                _selectedTimeSlot = null;
              });
            },
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withOpacity(0.1) : null,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: isSelected
                    ? Border.all(color: AppColors.primary, width: 2)
                    : null,
              ),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _scheduleService.formatDateShort(date),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected ? FontWeight.w600 : null,
                          color: isSelected ? AppColors.primary : null,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  if (isToday) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        'Сегодня',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.success,
                              fontSize: 10,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimeSelection() {
    if (_availableSlots.isEmpty && !_isLoading) {
      _loadAvailableSlots();
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_availableSlots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 64,
              color: AppColors.error.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Нет доступных слотов',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Выберите другую дату',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
      ),
      itemCount: _availableSlots.length,
      itemBuilder: (context, index) {
        final slot = _availableSlots[index];
        final isSelected = _selectedTimeSlot?.startTime == slot.startTime;

        return MinimalCard(
          child: InkWell(
            onTap: slot.isAvailable
                ? () {
                    setState(() {
                      _selectedTimeSlot = slot;
                    });
                  }
                : null,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Container(
              decoration: BoxDecoration(
                color: !slot.isAvailable
                    ? Colors.grey.withOpacity(0.1)
                    : isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : null,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: isSelected
                    ? Border.all(color: AppColors.primary, width: 2)
                    : null,
              ),
              child: Center(
                child: Text(
                  slot.startTimeFormatted,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: isSelected ? FontWeight.w600 : null,
                        color: !slot.isAvailable
                            ? Colors.grey
                            : isSelected
                                ? AppColors.primary
                                : null,
                        decoration: !slot.isAvailable
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  setState(() {
                    _currentStep--;
                    if (_currentStep == 2) {
                      _selectedTimeSlot = null;
                    }
                  });
                },
                child: const Text('Назад'),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _canProceed() ? _handleNext : null,
              child: _isBooking
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(_currentStep == 3 ? 'Подтвердить' : 'Далее'),
            ),
          ),
        ],
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _selectedService != null;
      case 1:
        return _selectedMaster != null;
      case 2:
        return _selectedDate != null;
      case 3:
        return _selectedTimeSlot != null;
      default:
        return false;
    }
  }

  void _handleNext() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
    } else {
      _confirmBooking();
    }
  }
}
