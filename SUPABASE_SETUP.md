# Настройка Supabase для Beauty Appointment

## Информация о подключении

Проект использует Supabase PostgreSQL в качестве базы данных.

**Project Reference:** `sbp_3e5bfc8125d5254453d68a14cc80fc8fb7d068b0`

## Шаги настройки

### 1. Получите пароль базы данных

1. Откройте ваш проект Supabase
2. Перейдите в Settings → Database
3. Скопируйте пароль базы данных (Database Password)

### 2. Обновите .env файл

Откройте файл `backend/.env` и замените `your_supabase_password_here` на ваш реальный пароль:

```env
DB_PASSWORD=ваш_реальный_пароль
```

### 3. Запустите миграции

Выполните миграции для создания таблиц в Supabase:

```bash
cd backend
npm run migrate
```

### 4. Проверьте подключение

Запустите сервер:

```bash
npm run dev
```

Если подключение успешно, вы увидите сообщение:
```
Connected to PostgreSQL database
Server running on port 3000
```

## Структура базы данных

После выполнения миграций будут созданы следующие таблицы:

### users
- id (SERIAL PRIMARY KEY)
- email (VARCHAR UNIQUE)
- password (VARCHAR)
- name (VARCHAR)
- role (VARCHAR) - 'client', 'master', 'admin'
- phone (VARCHAR)
- created_at (TIMESTAMP)

### services
- id (SERIAL PRIMARY KEY)
- name (VARCHAR)
- description (TEXT)
- price (DECIMAL)
- duration_minutes (INTEGER)
- created_at (TIMESTAMP)

### appointments
- id (SERIAL PRIMARY KEY)
- client_id (INTEGER) → users.id
- master_id (INTEGER) → users.id
- service_id (INTEGER) → services.id
- appointment_date (TIMESTAMP)
- status (VARCHAR) - 'pending', 'confirmed', 'completed', 'cancelled'
- notes (TEXT)
- created_at (TIMESTAMP)

### reviews
- id (SERIAL PRIMARY KEY)
- appointment_id (INTEGER) → appointments.id
- client_id (INTEGER) → users.id
- master_id (INTEGER) → users.id
- rating (INTEGER) - 1-5
- comment (TEXT)
- created_at (TIMESTAMP)

## Создание первого администратора

После запуска сервера создайте администратора через API:

**PowerShell:**
```powershell
$body = @{
    email = "admin@test.com"
    password = "123456"
    name = "Admin"
    role = "admin"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/api/auth/register" -Method Post -Body $body -ContentType "application/json"
```

**Или через curl:**
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@test.com",
    "password": "123456",
    "name": "Admin",
    "role": "admin"
  }'
```

## Просмотр данных в Supabase

1. Откройте Supabase Dashboard
2. Перейдите в Table Editor
3. Выберите нужную таблицу для просмотра/редактирования данных

## Настройки безопасности

### Row Level Security (RLS)

Supabase по умолчанию включает RLS. Для работы через backend API нужно:

1. Перейдите в Authentication → Policies
2. Для каждой таблицы создайте политику, разрешающую все операции для service_role
3. Или отключите RLS для таблиц (не рекомендуется для продакшена):

```sql
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
ALTER TABLE services DISABLE ROW LEVEL SECURITY;
ALTER TABLE appointments DISABLE ROW LEVEL SECURITY;
ALTER TABLE reviews DISABLE ROW LEVEL SECURITY;
```

## Резервное копирование

Supabase автоматически создает резервные копии. Для ручного экспорта:

1. Перейдите в Database → Backups
2. Нажмите "Download backup"

## Troubleshooting

### Ошибка подключения
```
Error: connect ECONNREFUSED
```
**Решение:** Проверьте правильность пароля в .env файле

### SSL ошибка
```
Error: self signed certificate
```
**Решение:** Убедитесь, что `DB_SSL=true` в .env файле

### Таблицы не созданы
**Решение:** Запустите миграции: `npm run migrate`

## Полезные ссылки

- [Supabase Dashboard](https://supabase.com/dashboard)
- [Supabase Documentation](https://supabase.com/docs)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
