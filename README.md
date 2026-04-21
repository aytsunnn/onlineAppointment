# Beauty Appointment

Flutter приложение для онлайн-записи на бьюти процедуры с Node.js + Supabase PostgreSQL бэкендом.

## Технологии

### Frontend
- Flutter / Dart
- Provider (State Management)
- HTTP для REST API
- Material Design 3

### Backend
- Node.js + Express
- Supabase PostgreSQL
- JWT Authentication
- bcryptjs

## Структура проекта

```
onlineAppointment/
├── backend/              # Node.js Backend
│   ├── src/
│   │   ├── config/      # Конфигурация
│   │   ├── database/    # Миграции БД
│   │   ├── middleware/  # JWT middleware
│   │   ├── routes/      # API endpoints
│   │   └── server.js    # Главный файл
│   └── package.json
│
└── lib/                 # Flutter приложение
    ├── models/          # Модели данных
    ├── services/        # API сервисы
    ├── providers/       # State management
    ├── screens/         # UI экраны
    ├── utils/           # Утилиты
    └── main.dart
```

## Быстрый старт

### 1. Настройте Supabase

Проект использует Supabase PostgreSQL в качестве базы данных.

**Project Reference:** `sbp_3e5bfc8125d5254453d68a14cc80fc8fb7d068b0`

Подробная инструкция: [SUPABASE_SETUP.md](SUPABASE_SETUP.md)

### 2. Настройте Backend

```bash
cd backend

# Создайте .env файл
copy .env.example .env

# Отредактируйте .env:
# - DB_PASSWORD (ваш пароль Supabase)
# - JWT_SECRET (случайная строка минимум 32 символа)

# Установите зависимости
npm install

# Запустите миграции
npm run migrate

# Запустите сервер
npm run dev
```

Сервер запустится на http://localhost:3000

### 3. Создайте администратора

**Через PowerShell:**
```powershell
$body = @{
    email = "admin@test.com"
    password = "123456"
    name = "Admin"
    role = "admin"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/api/auth/register" -Method Post -Body $body -ContentType "application/json"
```

**Или через Supabase Dashboard:**
- Откройте Table Editor → users
- Добавьте запись вручную

### 4. Запустите Flutter приложение

```bash
flutter pub get
flutter run -d chrome
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Регистрация
- `POST /api/auth/login` - Вход

### Users
- `GET /api/users/me` - Текущий пользователь
- `GET /api/users/masters` - Список мастеров

### Services
- `GET /api/services` - Все услуги
- `POST /api/services` - Создать услугу (admin)
- `PUT /api/services/:id` - Обновить услугу (admin)
- `DELETE /api/services/:id` - Удалить услугу (admin)

### Appointments
- `GET /api/appointments/my` - Мои записи
- `POST /api/appointments` - Создать запись
- `PATCH /api/appointments/:id/status` - Обновить статус
- `DELETE /api/appointments/:id` - Отменить запись

### Reviews
- `GET /api/reviews/master/:masterId` - Отзывы о мастере
- `POST /api/reviews` - Создать отзыв

## Роли пользователей

### Клиент
- Просмотр услуг
- Запись на процедуры
- Управление своими записями
- Оставление отзывов

### Мастер
- Просмотр записей к себе
- Подтверждение/отмена записей
- Управление расписанием

### Администратор
- Управление услугами
- Полный доступ к системе

## Документация

- `backend/README.md` - Полная документация API
- `backend/SETUP.md` - Детальная настройка Backend
- `MIGRATION_GUIDE.md` - Руководство по миграции с Firebase

## Разработка

```bash
# Backend
cd backend
npm run dev          # Разработка с автоперезагрузкой
npm start            # Продакшен

# Flutter
flutter run -d chrome    # Web
flutter run -d android   # Android
flutter run -d ios       # iOS

# Сборка
flutter build web
flutter build apk
flutter build ios
```

## База данных

### Supabase Dashboard

Для просмотра и управления данными:

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard)
2. Выберите ваш проект
3. Перейдите в Table Editor
4. Выберите нужную таблицу

### Полезные SQL команды

```sql
-- Показать всех пользователей
SELECT * FROM users;

-- Изменить роль пользователя
UPDATE users SET role = 'admin' WHERE email = 'user@example.com';

-- Показать все записи
SELECT * FROM appointments;

-- Показать все услуги
SELECT * FROM services;
```

## Возможные проблемы

### Backend не запускается
- Проверьте, что Supabase доступен
- Проверьте данные в `.env`
- Убедитесь, что порт 3000 свободен

### Ошибка подключения к БД
```
Error: connect ECONNREFUSED
```
**Решение:** Убедитесь, что пароль Supabase в `.env` правильный и `DB_SSL=true`

### SSL ошибка
```
Error: self signed certificate
```
**Решение:** Убедитесь, что `DB_SSL=true` в .env файле

### Flutter ошибки компиляции
```bash
flutter clean
flutter pub get
flutter run
```

## Преимущества архитектуры

✅ Полный контроль над данными  
✅ Supabase PostgreSQL (бесплатный tier)  
✅ JWT аутентификация  
✅ Масштабируемость  
✅ Автоматические бэкапы  
✅ Встроенная панель управления БД  

## Документация

- `SUPABASE_SETUP.md` - Настройка Supabase
- `backend/README.md` - Полная документация API
- `MIGRATION_GUIDE.md` - Руководство по миграции с Firebase
- `TECHNICAL_SPEC.md` - Техническое задание