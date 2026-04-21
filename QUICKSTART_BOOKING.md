# Быстрый старт - Система записи на услуги

## Шаг 1: Обновление базы данных

1. Откройте Supabase SQL Editor
2. Выполните скрипт `backend/supabase_schedule_schema.sql`

```sql
-- Это создаст таблицы:
-- - master_schedules (расписание мастеров)
-- - master_breaks (перерывы)
-- - master_services (связь мастеров с услугами)
```

## Шаг 2: Запуск backend

```bash
cd backend
npm start
```

Сервер запустится на `http://localhost:3000`

## Шаг 3: Настройка тестовых данных

### Создайте расписание для мастера

```bash
curl -X POST "http://localhost:3000/api/slots/schedule" \
  -H "Authorization: Bearer YOUR_MASTER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "master_id": 2,
    "day_of_week": 1,
    "start_time": "09:00",
    "end_time": "18:00",
    "is_active": true
  }'
```

Повторите для всех дней недели (day_of_week: 1-5 для Пн-Пт)

### Свяжите мастера с услугами

```bash
curl -X POST "http://localhost:3000/api/slots/master-services" \
  -H "Authorization: Bearer YOUR_MASTER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "master_id": 2,
    "service_id": 1
  }'
```

## Шаг 4: Тестирование в приложении

### Для клиента:

1. Откройте приложение Flutter
2. Перейдите в раздел "Услуги"
3. Выберите услугу
4. Выберите мастера
5. Откроется экран `BookingSlotScreen` с:
   - Календарем для выбора даты
   - Доступными слотами времени
   - Полем для примечаний
6. Выберите время и нажмите "Записаться"

### Проверка доступных слотов через API:

```bash
curl "http://localhost:3000/api/slots/available?master_id=2&service_id=1&date=2026-04-22" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Ответ:
```json
{
  "slots": ["09:00", "09:30", "10:00", "10:30", ...]
}
```

## Шаг 5: Создание записи

```bash
curl -X POST "http://localhost:3000/api/appointments" \
  -H "Authorization: Bearer YOUR_CLIENT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "master_id": 2,
    "service_id": 1,
    "appointment_date": "2026-04-22T10:00:00.000Z",
    "notes": "Первый раз"
  }'
```

## Основные возможности

✅ **Расписание мастеров** - настройка рабочих часов по дням недели
✅ **Перерывы** - добавление обедов и выходных дней
✅ **Связь мастер-услуга** - мастер может предоставлять несколько услуг
✅ **Автоматический расчет слотов** - система сама вычисляет свободное время
✅ **Предотвращение конфликтов** - невозможно записаться на занятое время
✅ **Валидация** - проверка, что мастер предоставляет выбранную услугу

## Структура файлов

### Backend:
- `backend/supabase_schedule_schema.sql` - схема БД
- `backend/src/routes/slots.js` - API endpoints для слотов
- `backend/src/routes/appointments.js` - обновленный API записей

### Frontend:
- `lib/services/slot_service.dart` - сервис работы со слотами
- `lib/screens/client/booking_slot_screen.dart` - экран выбора времени
- `lib/utils/app_colors.dart` - цветовая схема

## Готово! 🎉

Система полностью функциональна и готова к использованию.
