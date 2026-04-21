# Скрипт для настройки .env файла
# Запустите этот скрипт в PowerShell

Write-Host "=== Настройка Backend для Supabase ===" -ForegroundColor Green
Write-Host ""

# Запрос пароля
$password = Read-Host "Введите пароль от Supabase PostgreSQL"

# Генерация JWT секрета
$jwtSecret = -join ((65..90) + (97..122) + (48..57) | Get-Random -Count 32 | ForEach-Object {[char]$_})

# Создание .env файла
$envContent = @"
# Environment variables
NODE_ENV=development
PORT=3000

# Database - Supabase PostgreSQL
DB_HOST=aws-0-eu-central-1.pooler.supabase.com
DB_PORT=6543
DB_NAME=postgres
DB_USER=postgres.sbp_3e5bfc8125d5254453d68a14cc80fc8fb7d068b0
DB_PASSWORD=$password
DB_SSL=true

# JWT
JWT_SECRET=$jwtSecret
JWT_EXPIRES_IN=7d
"@

# Сохранение файла
$envContent | Out-File -FilePath ".env" -Encoding UTF8 -NoNewline

Write-Host ""
Write-Host "✅ Файл .env успешно создан!" -ForegroundColor Green
Write-Host ""
Write-Host "Следующие шаги:" -ForegroundColor Yellow
Write-Host "1. npm run migrate  - Запустить миграции"
Write-Host "2. npm run dev      - Запустить сервер"
Write-Host ""
