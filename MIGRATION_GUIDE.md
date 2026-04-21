# Миграция с Firebase на PostgreSQL + REST API

## Что было сделано

### Backend (Node.js + Express + PostgreSQL)

✅ Создан полноценный REST API сервер
✅ Реализована аутентификация с JWT токенами
✅ Созданы все необходимые endpoints
✅ Настроена PostgreSQL база данных
✅ Добавлена валидация и обработка ошибок

### Frontend (Flutter)

✅ Удалены зависимости Firebase
✅ Добавлен HTTP клиент для работы с API
✅ Обновлены модели данных
✅ Созданы новые сервисы для работы с REST API
✅ Обновлен AuthProvider

## Структура проекта

```
onlineAppointment/
├── backend/                    # Node.js Backend
│   ├── src/
│   │   ├── config/
│   │   │   └── database.js    # PostgreSQL конфигурация
│   │   ├── database/
│   │   │   └── migrate.js     # Миграции БД
│   │   ├── middleware/
│   │   │   └── auth.js        # JWT middleware
│   │   ├── routes/
│   │   │   ├── auth.js        # Аутентификация
│   │   │   ├── users.js       # Пользователи
│   │   │   ├── services.js    # Услуги
│   │   │   ├── appointments.js # Записи
│   │   │   └── reviews.js     # Отзывы
│   │   └── server.js          # Главный файл
│   ├── .env                   # Переменные окружения
│   ├── package.json
│   ├── README.md
│   └── SETUP.md               # Инструкция по настройке
│
└── lib/                       # Flutter приложение
    ├── models/                # Модели данных
    ├── services/              # API сервисы
    ├── providers/             # State management
    ├── screens/               # UI экраны
    ├── utils/                 # Утилиты
    └── main.dart
```

## Запуск проекта

### 1. Настройка PostgreSQL

```bash
# Установите PostgreSQL
# Создайте базу данных
psql -U postgres
CREATE DATABASE beauty_appointment;
\q
```

### 2. Настройка Backend

```bash
cd backend

# Создайте .env файл
copy .env.example .env

# Отредактируйте .env и укажите:
# - DB_PASSWORD (ваш пароль от PostgreSQL)
# - JWT_SECRET (случайная строка минимум 32 символа)

# Установите зависимости
npm install

# Запустите миграции
npm run migrate

# Запустите сервер
npm run dev
```

Сервер запустится на `http://localhost:3000`

### 3. Проверка Backend

Откройте браузер: `http://localhost:3000/health`

Должны увидеть:
```json
{
  "status": "OK",
  "timestamp": "2026-04-20T17:15:49.199Z"
}
```

### 4. Запуск Flutter приложения

```bash
# В корневой папке проекта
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
- `GET /api/services/:id` - Услуга по ID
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
- `GET /api/reviews/master/:masterId/rating` - Рейтинг мастера
- `POST /api/reviews` - Создать отзыв

## Тестирование API

### Регистрация администратора

```bash
curl -X POST http://localhost:3000/api/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"admin@test.com\",\"password\":\"123456\",\"name\":\"Admin\",\"role\":\"admin\"}"
```

### Вход

```bash
curl -X POST http://localhost:3000/api/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"admin@test.com\",\"password\":\"123456\"}"
```

Сохраните токен из ответа!

### Создание услуги

```bash
curl -X POST http://localhost:3000/api/services ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer ВАШ_ТОКЕН" ^
  -d "{\"name\":\"Маникюр\",\"description\":\"Классический маникюр\",\"price\":1500,\"duration_minutes\":90,\"category\":\"Ногтевой сервис\"}"
```

## Преимущества новой архитектуры

### ✅ Полный контроль
- Собственная база данных
- Гибкая настройка
- Нет зависимости от внешних сервисов

### ✅ Безопасность
- JWT аутентификация
- Хеширование паролей (bcrypt)
- Валидация данных
- Защита endpoints по ролям

### ✅ Масштабируемость
- PostgreSQL для больших объемов данных
- Возможность горизонтального масштабирования
- Кеширование и оптимизация запросов

### ✅ Экономия
- Нет платы за Firebase
- Бесплатный хостинг на VPS
- Контроль расходов

## Следующие шаги

1. **Завершите миграцию UI**
   - Обновите оставшиеся экраны для работы с REST API
   - Замените StreamBuilder на FutureBuilder
   - Исправьте типы данных (int вместо String для ID)

2. **Добавьте функционал**
   - Выбор мастера при записи
   - Загрузка изображений услуг
   - Фильтрация и поиск
   - Календарь записей

3. **Деплой**
   - Backend на VPS (DigitalOcean, AWS, Heroku)
   - Flutter Web на хостинг
   - Настройте HTTPS
   - Настройте CORS для продакшена

4. **Оптимизация**
   - Добавьте кеширование
   - Настройте индексы в PostgreSQL
   - Добавьте пагинацию для больших списков
   - Оптимизируйте запросы

## Полезные команды

### PostgreSQL
```bash
# Подключиться к БД
psql -U postgres -d beauty_appointment

# Показать таблицы
\dt

# Показать пользователей
SELECT * FROM users;

# Изменить роль пользователя
UPDATE users SET role = 'admin' WHERE email = 'user@example.com';
```

### Backend
```bash
# Разработка с автоперезагрузкой
npm run dev

# Продакшен
npm start

# Пересоздать таблицы
npm run migrate
```

### Flutter
```bash
# Запуск на разных платформах
flutter run -d chrome    # Web
flutter run -d android   # Android
flutter run -d ios       # iOS

# Сборка
flutter build web
flutter build apk
flutter build ios
```

## Документация

- `backend/README.md` - Документация API
- `backend/SETUP.md` - Настройка Backend
- `README.md` - Общая информация о проекте

## Поддержка

Если возникли проблемы:
1. Проверьте, что PostgreSQL запущен
2. Проверьте .env файл
3. Убедитесь, что порт 3000 свободен
4. Проверьте логи сервера

Успешной разработки! 🚀
