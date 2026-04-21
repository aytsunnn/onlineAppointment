# Настройка для реального устройства Android

## Проблема
При использовании реального Android устройства (не эмулятора) приложение не может подключиться к бэкенду, так как адрес `10.0.2.2` работает только для эмулятора.

## Решение

### Шаг 1: Убедитесь, что устройство и компьютер в одной сети

1. Компьютер и телефон должны быть подключены к одному Wi-Fi роутеру
2. IP-адрес вашего компьютера: **192.168.1.136**

### Шаг 2: Настройка бэкенда

Бэкенд уже настроен для прослушивания на всех интерфейсах (0.0.0.0).

**Файл:** `backend/src/server.js`
```javascript
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server is running on port ${PORT}`);
  console.log(`Server is accessible at:`);
  console.log(`  - Local:   http://localhost:${PORT}`);
  console.log(`  - Network: http://192.168.1.136:${PORT}`);
  console.log(`Environment: ${process.env.NODE_ENV}`);
});
```

### Шаг 3: Настройка API конфигурации

**Файл:** `lib/utils/api_config.dart`

Установите `_useRealDevice = true` для реального устройства:

```dart
class ApiConfig {
  // ВАЖНО: Измените это значение в зависимости от вашего устройства
  static const bool _useRealDevice = true;  // ← true для реального устройства
  
  static const String _localIp = '192.168.1.136';  // ← IP вашего компьютера
  
  static String get baseUrl {
    if (Platform.isAndroid) {
      if (_useRealDevice) {
        return 'http://$_localIp:3000/api';  // Реальное устройство
      } else {
        return 'http://10.0.2.2:3000/api';   // Эмулятор
      }
    } else {
      return 'http://localhost:3000/api';    // iOS
    }
  }
}
```

### Шаг 4: Запуск бэкенда

```bash
cd backend
npm run dev
```

Вы должны увидеть:
```
Server is running on port 3000
Server is accessible at:
  - Local:   http://localhost:3000
  - Network: http://192.168.1.136:3000
Environment: development
```

### Шаг 5: Проверка подключения

#### С компьютера:
```bash
curl http://192.168.1.136:3000/health
```

Ожидаемый ответ:
```json
{"status":"OK","timestamp":"2026-04-21T18:24:03.165Z"}
```

#### С телефона:
Откройте браузер на телефоне и перейдите по адресу:
```
http://192.168.1.136:3000/health
```

Если видите JSON с "status":"OK" - всё работает!

### Шаг 6: Запуск приложения

```bash
flutter run
```

Приложение автоматически подключится к серверу по адресу `http://192.168.1.136:3000/api`.

## Проверка логов

При входе в приложение вы должны увидеть в консоли:

```
🔐 AuthService: Attempting login for client@test.com
🌐 API URL: http://192.168.1.136:3000/api/auth/login
🌐 POST Request to: http://192.168.1.136:3000/api/auth/login
📤 Request body: {"email":"client@test.com","password":"123456"}
📥 Response status: 200
✅ Token saved successfully
```

## Переключение между эмулятором и реальным устройством

### Для реального устройства:
```dart
static const bool _useRealDevice = true;
```

### Для эмулятора:
```dart
static const bool _useRealDevice = false;
```

## Возможные проблемы

### Проблема 1: "Превышено время ожидания ответа от сервера"

**Причины:**
1. Телефон и компьютер в разных сетях
2. Брандмауэр блокирует порт 3000
3. Неправильный IP-адрес

**Решение:**
1. Убедитесь, что оба устройства в одной Wi-Fi сети
2. Проверьте IP-адрес компьютера:
   ```bash
   ipconfig
   ```
   Найдите IPv4-адрес для вашей Wi-Fi сети (обычно 192.168.x.x)

3. Откройте порт 3000 в брандмауэре Windows:
   - Откройте "Брандмауэр Windows"
   - Правила для входящих подключений
   - Создать правило
   - Порт → TCP → 3000
   - Разрешить подключение

### Проблема 2: "Нет подключения к интернету"

**Решение:**
Проверьте, что в `api_config.dart` установлен правильный IP-адрес:
```dart
static const String _localIp = '192.168.1.136';  // ← Ваш IP
```

### Проблема 3: Сервер не запускается

**Решение:**
1. Остановите все процессы Node.js:
   ```bash
   taskkill /F /IM node.exe
   ```

2. Запустите сервер заново:
   ```bash
   cd backend
   npm run dev
   ```

## Тестирование

### Тест 1: Проверка сервера с компьютера
```bash
curl http://192.168.1.136:3000/api/auth/login -X POST -H "Content-Type: application/json" -d "{\"email\":\"client@test.com\",\"password\":\"123456\"}"
```

### Тест 2: Проверка с телефона
1. Откройте приложение
2. Нажмите "Войти"
3. Введите: client@test.com / 123456
4. Проверьте логи в консоли Flutter

## Узнать IP-адрес компьютера

### Windows:
```bash
ipconfig
```
Ищите "IPv4-адрес" для вашего Wi-Fi адаптера (обычно начинается с 192.168)

### macOS/Linux:
```bash
ifconfig
```
или
```bash
ip addr show
```

## Текущая конфигурация

- **IP компьютера:** 192.168.1.136
- **Порт бэкенда:** 3000
- **API URL для реального устройства:** http://192.168.1.136:3000/api
- **API URL для эмулятора:** http://10.0.2.2:3000/api

## Важно!

После изменения `_useRealDevice` или `_localIp` в `api_config.dart`:
1. Остановите приложение
2. Выполните `flutter clean`
3. Запустите приложение заново: `flutter run`

Это гарантирует, что изменения применятся.
