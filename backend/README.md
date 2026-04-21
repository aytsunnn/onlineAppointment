# Beauty Appointment Backend API

REST API для приложения онлайн-записи на бьюти процедуры.

## Технологии

- Node.js + Express
- PostgreSQL
- JWT Authentication
- bcryptjs для хеширования паролей

## Установка

### 1. Установите зависимости

```bash
cd backend
npm install
```

### 2. Установите PostgreSQL

Скачайте и установите PostgreSQL с [официального сайта](https://www.postgresql.org/download/)

### 3. Создайте базу данных

```sql
CREATE DATABASE beauty_appointment;
```

### 4. Настройте переменные окружения

Скопируйте `.env.example` в `.env` и заполните:

```bash
cp .env.example .env
```

Отредактируйте `.env`:

```env
NODE_ENV=development
PORT=3000

DB_HOST=localhost
DB_PORT=5432
DB_NAME=beauty_appointment
DB_USER=postgres
DB_PASSWORD=ваш_пароль

JWT_SECRET=ваш_секретный_ключ_минимум_32_символа
JWT_EXPIRES_IN=7d
```

### 5. Запустите миграции

```bash
npm run migrate
```

### 6. Запустите сервер

```bash
# Development mode с автоперезагрузкой
npm run dev

# Production mode
npm start
```

Сервер запустится на `http://localhost:3000`

## API Endpoints

### Authentication

#### POST /api/auth/register
Регистрация нового пользователя

**Body:**
```json
{
  "email": "user@example.com",
  "password": "password123",
  "name": "Имя Пользователя",
  "phone": "+7 999 123-45-67",
  "role": "client"
}
```

**Response:**
```json
{
  "user": {
    "id": 1,
    "email": "user@example.com",
    "name": "Имя Пользователя",
    "role": "client"
  },
  "token": "jwt_token_here"
}
```

#### POST /api/auth/login
Вход в систему

**Body:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

### Users

#### GET /api/users/me
Получить данные текущего пользователя (требуется авторизация)

**Headers:**
```
Authorization: Bearer {token}
```

#### GET /api/users/masters
Получить список всех мастеров

### Services

#### GET /api/services
Получить все активные услуги

#### GET /api/services/:id
Получить услугу по ID

#### POST /api/services
Создать услугу (только для админа)

**Headers:**
```
Authorization: Bearer {token}
```

**Body:**
```json
{
  "name": "Маникюр",
  "description": "Классический маникюр",
  "price": 1500,
  "duration_minutes": 90,
  "category": "Ногтевой сервис"
}
```

#### PUT /api/services/:id
Обновить услугу (только для админа)

#### DELETE /api/services/:id
Удалить услугу (только для админа)

### Appointments

#### GET /api/appointments/my
Получить записи текущего пользователя

**Headers:**
```
Authorization: Bearer {token}
```

#### POST /api/appointments
Создать запись

**Body:**
```json
{
  "master_id": 2,
  "service_id": 1,
  "appointment_date": "2026-04-25T10:00:00Z",
  "notes": "Примечание"
}
```

#### PATCH /api/appointments/:id/status
Обновить статус записи

**Body:**
```json
{
  "status": "confirmed"
}
```

Статусы: `pending`, `confirmed`, `completed`, `cancelled`

#### DELETE /api/appointments/:id
Отменить запись

### Reviews

#### GET /api/reviews/master/:masterId
Получить отзывы о мастере

#### GET /api/reviews/master/:masterId/rating
Получить средний рейтинг мастера

#### POST /api/reviews
Создать отзыв

**Body:**
```json
{
  "master_id": 2,
  "appointment_id": 5,
  "rating": 5,
  "comment": "Отличная работа!"
}
```

## Структура базы данных

### users
- id (SERIAL PRIMARY KEY)
- email (VARCHAR UNIQUE)
- password_hash (VARCHAR)
- name (VARCHAR)
- phone (VARCHAR)
- photo_url (TEXT)
- role (VARCHAR: client, master, admin)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)

### services
- id (SERIAL PRIMARY KEY)
- name (VARCHAR)
- description (TEXT)
- price (DECIMAL)
- duration_minutes (INTEGER)
- image_url (TEXT)
- category (VARCHAR)
- is_active (BOOLEAN)
- created_at (TIMESTAMP)

### appointments
- id (SERIAL PRIMARY KEY)
- client_id (INTEGER FK)
- master_id (INTEGER FK)
- service_id (INTEGER FK)
- appointment_date (TIMESTAMP)
- status (VARCHAR)
- notes (TEXT)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)

### reviews
- id (SERIAL PRIMARY KEY)
- client_id (INTEGER FK)
- master_id (INTEGER FK)
- appointment_id (INTEGER FK)
- rating (INTEGER 1-5)
- comment (TEXT)
- created_at (TIMESTAMP)

## Тестирование API

Используйте Postman или curl для тестирования:

```bash
# Регистрация
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@test.com","password":"123456","name":"Admin","role":"admin"}'

# Вход
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@test.com","password":"123456"}'

# Получить услуги
curl http://localhost:3000/api/services
```

## Безопасность

- Пароли хешируются с помощью bcryptjs
- JWT токены для аутентификации
- Проверка ролей для защищенных endpoints
- Валидация входных данных с express-validator

## Разработка

```bash
# Установка зависимостей
npm install

# Запуск в режиме разработки
npm run dev

# Запуск миграций
npm run migrate
```
