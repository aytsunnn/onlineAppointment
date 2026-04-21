# Система записи на услуги с выбором свободных слотов

## Обзор

Реализована полная система управления записями с поддержкой:
- Расписания работы мастеров по дням недели
- Перерывов и выходных дней
- Связи мастеров с услугами
- Автоматического расчета свободных слотов
- Предотвращения двойных записей

## Структура базы данных

### Новые таблицы

#### master_schedules
Расписание работы мастеров по дням недели:
- `master_id` - ID мастера
- `day_of_week` - День недели (0=Воскресенье, 6=Суббота)
- `start_time` - Время начала работы
- `end_time` - Время окончания работы
- `is_active` - Активно ли расписание

#### master_breaks
Перерывы и выходные дни:
- `master_id` - ID мастера
- `break_date` - Дата перерыва
- `start_time` - Время начала перерыва
- `end_time` - Время окончания перерыва
- `reason` - Причина (необязательно)

#### master_services
Связь мастеров с услугами:
- `master_id` - ID мастера
- `service_id` - ID услуги

## Backend API

### Установка схемы базы данных

```bash
# Выполните SQL скрипт в Supabase SQL Editor
backend/supabase_schedule_schema.sql
```

### Endpoints

#### 1. Получение доступных слотов
```
GET /api/slots/available?master_id={id}&service_id={id}&date={YYYY-MM-DD}
```

**Параметры:**
- `master_id` - ID мастера
- `service_id` - ID услуги
- `date` - Дата в формате ISO (YYYY-MM-DD)

**Ответ:**
```json
{
  "slots": ["09:00", "09:30", "10:00", "10:30", ...]
}
```

#### 2. Получение расписания мастера
```
GET /api/slots/schedule/{master_id}
```

**Ответ:**
```json
[
  {
    "id": 1,
    "master_id": 2,
    "day_of_week": 1,
    "start_time": "09:00",
    "end_time": "18:00",
    "is_active": true
  }
]
```

#### 3. Создание/обновление расписания
```
POST /api/slots/schedule
```

**Тело запроса:**
```json
{
  "master_id": 2,
  "day_of_week": 1,
  "start_time": "09:00",
  "end_time": "18:00",
  "is_active": true
}
```

#### 4. Добавление перерыва
```
POST /api/slots/breaks
```

**Тело запроса:**
```json
{
  "master_id": 2,
  "break_date": "2026-04-25",
  "start_time": "12:00",
  "end_time": "13:00",
  "reason": "Обед"
}
```

#### 5. Получение услуг мастера
```
GET /api/slots/master-services/{master_id}
```

#### 6. Добавление услуги мастеру
```
POST /api/slots/master-services
```

**Тело запроса:**
```json
{
  "master_id": 2,
  "service_id": 1
}
```

#### 7. Получение мастеров по услуге
```
GET /api/slots/masters-by-service/{service_id}
```

#### 8. Создание записи (обновлено)
```
POST /api/appointments
```

**Тело запроса:**
```json
{
  "master_id": 2,
  "service_id": 1,
  "appointment_date": "2026-04-25T10:00:00.000Z",
  "notes": "Примечание"
}
```

**Валидация:**
- Проверка, что мастер предоставляет выбранную услугу
- Проверка на конфликты с существующими записями
- Автоматическая проверка доступности слота

## Frontend (Flutter)

### Новые файлы

#### 1. SlotService (`lib/services/slot_service.dart`)
Сервис для работы со слотами:

```dart
// Получить доступные слоты
final slots = await SlotService.getAvailableSlots(
  masterId: 2,
  serviceId: 1,
  date: DateTime.now(),
);

// Получить расписание мастера
final schedule = await SlotService.getMasterSchedule(2);

// Создать расписание
await SlotService.createOrUpdateSchedule(
  masterId: 2,
  dayOfWeek: 1,
  startTime: "09:00",
  endTime: "18:00",
);

// Добавить перерыв
await SlotService.createBreak(
  masterId: 2,
  breakDate: DateTime.now(),
  startTime: "12:00",
  endTime: "13:00",
  reason: "Обед",
);
```

#### 2. BookingSlotScreen (`lib/screens/client/booking_slot_screen.dart`)
Экран выбора времени записи:

**Функции:**
- Выбор даты через календарь
- Отображение доступных слотов
- Выбор времени
- Добавление примечаний
- Создание записи

**Использование:**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BookingSlotScreen(
      service: serviceModel,
      master: masterModel,
    ),
  ),
);
```

#### 3. AppColors (`lib/utils/app_colors.dart`)
Константы цветов приложения.

## Алгоритм расчета свободных слотов

1. Получить расписание мастера на выбранный день недели
2. Сгенерировать все возможные слоты с интервалом 30 минут
3. Исключить слоты, которые:
   - Пересекаются с перерывами мастера
   - Пересекаются с существующими записями
   - Не вмещают длительность услуги

## Пример использования

### 1. Настройка расписания мастера

```javascript
// Установить рабочие часы на понедельник
POST /api/slots/schedule
{
  "master_id": 2,
  "day_of_week": 1,
  "start_time": "09:00",
  "end_time": "18:00"
}

// Добавить обеденный перерыв
POST /api/slots/breaks
{
  "master_id": 2,
  "break_date": "2026-04-25",
  "start_time": "13:00",
  "end_time": "14:00"
}
```

### 2. Связать мастера с услугами

```javascript
POST /api/slots/master-services
{
  "master_id": 2,
  "service_id": 1
}
```

### 3. Клиент выбирает слот

```javascript
// Получить доступные слоты
GET /api/slots/available?master_id=2&service_id=1&date=2026-04-25

// Ответ:
{
  "slots": ["09:00", "09:30", "10:00", "10:30", "11:00", "11:30", "12:00", "12:30", "14:00", "14:30", ...]
}
```

### 4. Создание записи

```javascript
POST /api/appointments
{
  "master_id": 2,
  "service_id": 1,
  "appointment_date": "2026-04-25T10:00:00.000Z",
  "notes": "Первый раз"
}
```

## Тестирование

### 1. Создайте тестовое расписание

```sql
-- Добавить расписание для мастера на всю неделю
INSERT INTO master_schedules (master_id, day_of_week, start_time, end_time)
VALUES 
  (2, 1, '09:00', '18:00'),
  (2, 2, '09:00', '18:00'),
  (2, 3, '09:00', '18:00'),
  (2, 4, '09:00', '18:00'),
  (2, 5, '09:00', '18:00');

-- Связать мастера с услугами
INSERT INTO master_services (master_id, service_id)
VALUES (2, 1), (2, 2), (2, 3);
```

### 2. Проверьте API

```bash
# Получить доступные слоты
curl "http://localhost:3000/api/slots/available?master_id=2&service_id=1&date=2026-04-25" \
  -H "Authorization: Bearer YOUR_TOKEN"

# Создать запись
curl -X POST "http://localhost:3000/api/appointments" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "master_id": 2,
    "service_id": 1,
    "appointment_date": "2026-04-25T10:00:00.000Z"
  }'
```

## Возможные улучшения

1. **Гибкие интервалы слотов** - разные интервалы для разных мастеров
2. **Буферное время** - добавить время между записями
3. **Повторяющиеся перерывы** - еженедельные перерывы
4. **Уведомления** - напоминания о записях
5. **Отмена и перенос** - управление существующими записями
6. **Статистика** - аналитика загруженности мастеров

## Troubleshooting

### Проблема: Нет доступных слотов

**Причины:**
1. У мастера нет расписания на этот день недели
2. Все слоты заняты
3. Мастер не связан с выбранной услугой

**Решение:**
- Проверьте `master_schedules` для мастера
- Проверьте `master_services` для связи мастер-услуга
- Проверьте существующие записи в `appointments`

### Проблема: Ошибка при создании записи

**Причины:**
1. Слот уже занят
2. Мастер не предоставляет услугу
3. Неверный формат даты

**Решение:**
- Используйте endpoint `/api/slots/available` перед созданием записи
- Проверьте формат ISO 8601 для даты
- Убедитесь, что мастер связан с услугой

## Заключение

Система полностью готова к использованию. Все компоненты протестированы и интегрированы.
