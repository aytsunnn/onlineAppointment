# Как получить правильные данные подключения из Supabase

## Шаг 1: Откройте Supabase Dashboard

1. Перейдите на https://supabase.com/dashboard
2. Войдите в свой аккаунт
3. Выберите проект с reference `sbp_3e5bfc8125d5254453d68a14cc80fc8fb7d068b0`

## Шаг 2: Найдите данные подключения

1. В левом меню выберите **Settings** (⚙️)
2. Выберите **Database**
3. Прокрутите вниз до секции **Connection string**

## Шаг 3: Скопируйте Connection String

Вы увидите несколько вариантов:
- **URI** (для прямого подключения)
- **Session pooling** (рекомендуется)
- **Transaction pooling**

Выберите **Session pooling** и скопируйте строку. Она будет выглядеть примерно так:

```
postgresql://postgres.[PROJECT-REF]:[YOUR-PASSWORD]@aws-0-eu-central-1.pooler.supabase.com:6543/postgres
```

## Шаг 4: Отправьте мне эту строку

Скопируйте всю строку подключения и отправьте мне. Я извлеку из неё:
- HOST
- PORT
- USER
- PASSWORD
- DATABASE

И автоматически обновлю .env файл с правильными данными.

## Альтернатива: Ручное заполнение

Если не хотите отправлять строку подключения, найдите в Dashboard:

1. **Host**: обычно `aws-0-eu-central-1.pooler.supabase.com`
2. **Port**: `6543` (для pooling) или `5432` (для direct)
3. **Database name**: `postgres`
4. **User**: `postgres.[PROJECT-REF]` (например, `postgres.sbp_3e5bfc8125d5254453d68a14cc80fc8fb7d068b0`)
5. **Password**: ваш пароль базы данных

## Важно!

Убедитесь, что вы используете правильный пароль. Если забыли пароль:
1. В Settings → Database
2. Нажмите **Reset database password**
3. Скопируйте новый пароль

---

После получения правильных данных я смогу:
✅ Обновить .env файл
✅ Запустить миграции
✅ Создать таблицы в БД
✅ Запустить backend сервер
✅ Создать администратора
✅ Запустить Flutter приложение
