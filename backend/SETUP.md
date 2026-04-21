# Настройка Backend + PostgreSQL

## Шаг 1: Установка PostgreSQL

### Windows:

1. Скачайте PostgreSQL с https://www.postgresql.org/download/windows/
2. Запустите установщик
3. Выберите компоненты: PostgreSQL Server, pgAdmin 4, Command Line Tools
4. Установите пароль для пользователя `postgres` (запомните его!)
5. Порт по умолчанию: 5432
6. Завершите установку

### Проверка установки:

```bash
psql --version
```

## Шаг 2: Создание базы данных

Откройте pgAdmin 4 или командную строку:

```bash
# Войдите в PostgreSQL
psql -U postgres

# Создайте базу данных
CREATE DATABASE beauty_appointment;

# Выйдите
\q
```

## Шаг 3: Настройка Backend

### 3.1 Создайте .env файл

В папке `backend` создайте файл `.env`:

```bash
cd backend
copy .env.example .env
```

### 3.2 Отредактируйте .env

Откройте `.env` и заполните:

```env
NODE_ENV=development
PORT=3000

# Настройки PostgreSQL
DB_HOST=localhost
DB_PORT=5432
DB_NAME=beauty_appointment
DB_USER=postgres
DB_PASSWORD=ваш_пароль_от_postgres

# JWT секрет (сгенерируйте случайную строку)
JWT_SECRET=super_secret_key_change_this_in_production_32chars
JWT_EXPIRES_IN=7d
```

**ВАЖНО:** Замените `ваш_пароль_от_postgres` на пароль, который вы установили при установке PostgreSQL!

## Шаг 4: Запуск миграций

Создайте таблицы в базе данных:

```bash
cd backend
npm run migrate
```

Вы должны увидеть:
```
Connected to PostgreSQL database
Database tables created successfully
Migration completed
```

## Шаг 5: Запуск Backend сервера

```bash
npm run dev
```

Вы должны увидеть:
```
Server is running on port 3000
Environment: development
Connected to PostgreSQL database
```

## Шаг 6: Проверка работы API

Откройте браузер и перейдите на:
```
http://localhost:3000/health
```

Должны увидеть:
```json
{
  "status": "OK",
  "timestamp": "2026-04-20T17:13:25.204Z"
}
```

## Шаг 7: Создание первого администратора

### Через Postman или curl:

```bash
curl -X POST http://localhost:3000/api/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"admin@test.com\",\"password\":\"123456\",\"name\":\"Admin\",\"role\":\"admin\"}"
```

Ответ:
```json
{
  "user": {
    "id": 1,
    "email": "admin@test.com",
    "name": "Admin",
    "role": "admin"
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

Сохраните токен - он понадобится для авторизованных запросов!

## Шаг 8: Добавление тестовых данных

### Создайте услугу:

```bash
curl -X POST http://localhost:3000/api/services ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer ВАШ_ТОКЕН" ^
  -d "{\"name\":\"Маникюр\",\"description\":\"Классический маникюр с покрытием\",\"price\":1500,\"duration_minutes\":90,\"category\":\"Ногтевой сервис\"}"
```

### Создайте мастера:

```bash
curl -X POST http://localhost:3000/api/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"master@test.com\",\"password\":\"123456\",\"name\":\"Мария Иванова\",\"phone\":\"+7 999 123-45-67\",\"role\":\"master\"}"
```

## Возможные проблемы

### Ошибка подключения к базе данных

```
Error: connect ECONNREFUSED 127.0.0.1:5432
```

**Решение:**
- Убедитесь, что PostgreSQL запущен
- Проверьте правильность данных в `.env`
- Проверьте, что порт 5432 не занят

### Ошибка аутентификации

```
password authentication failed for user "postgres"
```

**Решение:**
- Проверьте пароль в `.env`
- Убедитесь, что используете правильного пользователя

### Таблицы не создаются

**Решение:**
```bash
# Удалите базу и создайте заново
psql -U postgres
DROP DATABASE beauty_appointment;
CREATE DATABASE beauty_appointment;
\q

# Запустите миграции снова
npm run migrate
```

## Полезные команды PostgreSQL

```bash
# Войти в PostgreSQL
psql -U postgres

# Подключиться к базе
\c beauty_appointment

# Показать все таблицы
\dt

# Показать структуру таблицы
\d users

# Показать всех пользователей
SELECT * FROM users;

# Выйти
\q
```

## Следующие шаги

После успешного запуска бэкенда:

1. Обновите Flutter приложение для работы с REST API
2. Настройте CORS для продакшена
3. Добавьте SSL сертификаты для HTTPS
4. Настройте деплой на сервер

## Структура проекта

```
backend/
├── src/
│   ├── config/
│   │   └── database.js       # Конфигурация PostgreSQL
│   ├── database/
│   │   └── migrate.js        # Миграции БД
│   ├── middleware/
│   │   └── auth.js           # JWT middleware
│   ├── routes/
│   │   ├── auth.js           # Аутентификация
│   │   ├── users.js          # Пользователи
│   │   ├── services.js       # Услуги
│   │   ├── appointments.js   # Записи
│   │   └── reviews.js        # Отзывы
│   └── server.js             # Главный файл
├── .env                      # Переменные окружения
├── .env.example              # Пример .env
├── package.json
└── README.md
```
