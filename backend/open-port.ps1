# Открытие порта 3000 в брандмауэре Windows
# Запустите этот скрипт от имени администратора

Write-Host "Открытие порта 3000 для Node.js сервера..." -ForegroundColor Green

# Добавляем правило для входящих подключений
netsh advfirewall firewall add rule name="Node.js Server Port 3000" dir=in action=allow protocol=TCP localport=3000

Write-Host "Порт 3000 успешно открыт!" -ForegroundColor Green
Write-Host ""
Write-Host "Теперь ваш сервер доступен по адресу:" -ForegroundColor Yellow
Write-Host "  http://192.168.1.136:3000" -ForegroundColor Cyan
Write-Host ""
Write-Host "Нажмите любую клавишу для выхода..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
