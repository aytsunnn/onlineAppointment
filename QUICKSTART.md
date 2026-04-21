# Быстрый старт с Supabase

## Что было сделано

✅ Обновлена конфигурация базы данных для работы с Supabase  
✅ Добавлена поддержка SSL подключения  
✅ Обновлены файлы .env и .env.example  
✅ Создана документация SUPABASE_SETUP.md  

## Следующие шаги

### 1. Получите пароль Supabase

1. Откройте [Supabase Dashboard](https://supabase.com/dashboard)
2. Выберите проект `sbp_3e5bfc8125d5254453d68a14cc80fc8fb7d068b0`
3. Перейдите в Settings → Database
4. Скопируйте Database Password

### 2. Обновите .env файл

Откройте `backend/.env` и замените:

```env
DB_PASSWORD=ваш_реальный_пароль_supabase
JWT_SECRET=создайте_случайную_строку_минимум_32_символа
```

### 3. Установите зависимости и запустите миграции

```bash
cd backend
npm install
npm run migrate
```

### 4. Запустите backend сервер

```bash
npm run dev
```

Вы должны увидеть:
```
Connected to PostgreSQL database
Server running on port 3000
```

### 5. Создайте администратора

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

### 6. Запустите Flutter приложение

```bash
flutter pub get
flutter run -d chrome
```

## Проверка в Supabase Dashboard

1. Откройте Table Editor
2. Выберите таблицу `users`
3. Вы должны увидеть созданного администратора

## Готово!

Теперь вы можете:
- Войти в приложение как admin@test.com / 123456
- Добавлять услуги через админ-панель
- Создавать мастеров и клиентов
- Тестировать функционал записи

## Реализованный функционал

✅ Онбординг (3 слайда)  
✅ Гостевой режим с поиском  
✅ Главный экран клиента с категориями  
✅ Детальная информация об услуге  
✅ Выбор мастера  
✅ Календарь выбора даты и времени  
✅ Подтверждение записи  
✅ Экран "Мои записи"  
✅ Отмена записи (>2 часа до начала)  

## Структура БД

После миграций будут созданы таблицы:
- `users` - пользователи (клиенты, мастера, админы)
- `services` - услуги
- `appointments` - записи
- `reviews` - отзывы

Подробнее см. SUPABASE_SETUP.md
