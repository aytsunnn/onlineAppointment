# Система дизайна с Glassmorphism

## Обзор

Реализована полная система дизайна согласно ТЗ с эффектом glassmorphism, поддержкой светлой и тёмной тем, адаптивностью и доступностью.

## Структура

```
lib/core/theme/
├── app_theme.dart          # Главная тема приложения
├── app_colors.dart         # Цветовая схема
├── app_constants.dart      # Константы (отступы, размеры, радиусы)
├── glass_widgets.dart      # Glassmorphism компоненты
├── animations.dart         # Анимации и переходы
├── responsive.dart         # Адаптивность
└── theme.dart             # Экспорт всех компонентов

lib/widgets/
├── common_widgets.dart     # Общие виджеты (карточки, состояния)
└── glass_widgets.dart      # Специфичные glass компоненты
```

## Основные компоненты

### Цвета (AppColors)
- **Акцентный**: Синий (#2563EB)
- **Успех**: Зелёный (#10B981)
- **Ошибка**: Красный (#EF4444)
- **Предупреждение**: Оранжевый (#F59E0B)

### Отступы (AppSpacing)
- Сетка 8px: xs(4), sm(8), md(16), lg(24), xl(32), xxl(48)
- Горизонтальные отступы: 16px (мобильные), 24px (планшеты)

### Скругления (AppRadius)
- Кнопки: 12px
- Карточки: 16px
- Поля ввода: 12px
- Изображения: 12px

### Типографика
- **Заголовки экранов**: 24-28px, полужирное
- **Заголовки карточек**: 18-20px, полужирное
- **Основной текст**: 16px
- **Второстепенный**: 14px, серый
- **Вспомогательный**: 12px, светло-серый

## Glassmorphism компоненты

### GlassContainer
Базовый контейнер с эффектом размытия:
```dart
GlassContainer(
  blur: 10,
  opacity: 0.1,
  child: YourWidget(),
)
```

### GlassCard
Карточка с glassmorphism:
```dart
GlassCard(
  onTap: () {},
  child: YourContent(),
)
```

### GlassButton
Кнопка с эффектом:
```dart
GlassButton(
  text: 'Записаться',
  icon: Icons.check,
  isPrimary: true,
  onPressed: () {},
)
```

### GlassAppBar
AppBar с размытием:
```dart
GlassAppBar(
  title: 'Заголовок',
  actions: [...],
)
```

### GlassBottomNav
Нижняя навигация с glassmorphism:
```dart
GlassBottomNav(
  currentIndex: 0,
  onTap: (index) {},
  items: [...],
)
```

## Готовые виджеты

### ServiceCard
Карточка услуги:
```dart
ServiceCard(
  title: 'Стрижка',
  description: 'Описание',
  price: 1500,
  durationMinutes: 60,
  imageUrl: 'url',
  onTap: () {},
)
```

### AppointmentCard
Карточка записи:
```dart
AppointmentCard(
  serviceName: 'Стрижка',
  masterName: 'Иван',
  appointmentDate: DateTime.now(),
  status: 'confirmed',
  onTap: () {},
  onCancel: () {},
)
```

### EmptyState
Пустое состояние:
```dart
EmptyState(
  icon: Icons.search_off,
  title: 'Ничего не найдено',
  subtitle: 'Попробуйте изменить фильтры',
  actionText: 'Сбросить',
  onAction: () {},
)
```

### LoadingSkeleton
Скелетон загрузки:
```dart
LoadingSkeleton(itemCount: 3)
```

### ErrorState
Состояние ошибки:
```dart
ErrorState(
  message: 'Не удалось загрузить данные',
  onRetry: () {},
)
```

## Анимации

### Переходы между экранами
```dart
Navigator.push(
  context,
  SlidePageRoute(page: NextScreen()),
);

Navigator.push(
  context,
  FadePageRoute(page: NextScreen()),
);

Navigator.push(
  context,
  ModalPageRoute(page: ModalScreen()),
);
```

### Анимированные виджеты
```dart
FadeInWidget(
  delay: Duration(milliseconds: 100),
  child: YourWidget(),
)

AnimatedRipple(
  onTap: () {},
  child: YourWidget(),
)

ShimmerLoading(
  isLoading: true,
  child: YourWidget(),
)
```

## Адаптивность

### ResponsiveBuilder
```dart
ResponsiveBuilder(
  mobile: MobileLayout(),
  tablet: TabletLayout(),
  desktop: DesktopLayout(),
)
```

### ResponsiveContainer
```dart
ResponsiveContainer(
  maxWidth: 1200,
  child: YourContent(),
)
```

### ResponsiveGrid
```dart
ResponsiveGrid(
  mobileColumns: 1,
  tabletColumns: 2,
  desktopColumns: 3,
  children: [...],
)
```

### Проверка размера экрана
```dart
if (ScreenSize.isMobile(context)) {
  // Мобильная версия
}
```

## Доступность

### AccessibleText
Текст с поддержкой масштабирования:
```dart
AccessibleText(
  'Текст',
  style: theme.textTheme.bodyLarge,
)
```

### MinTouchTarget
Минимальная область нажатия 44x44:
```dart
MinTouchTarget(
  onTap: () {},
  child: Icon(Icons.close),
)
```

## Использование

### В main.dart
```dart
import 'core/theme/app_theme.dart';

MaterialApp(
  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: ThemeMode.system,
  ...
)
```

### В виджетах
```dart
import 'package:your_app/core/theme/theme.dart';

// Доступ к цветам
AppColors.primary
AppColors.success

// Доступ к константам
AppSpacing.md
AppRadius.card
AppSizes.buttonHeight

// Использование темы
final theme = Theme.of(context);
theme.textTheme.titleLarge
theme.colorScheme.primary
```

## Особенности реализации

✅ Полная поддержка светлой и тёмной тем
✅ Glassmorphism эффект на всех ключевых элементах
✅ Скругления 12-16px согласно ТЗ
✅ Сетка отступов 8px
✅ Типографика с правильной иерархией
✅ Цветовая схема для состояний (успех, ошибка, предупреждение)
✅ Минимальная область нажатия 44x44 (WCAG)
✅ Контрастность текста WCAG AA
✅ Адаптивность для мобильных, планшетов и десктопа
✅ Плавные анимации 250-300ms
✅ Состояния загрузки, ошибки, пустые состояния
✅ Ripple эффекты на интерактивных элементах

## Breakpoints

- **Mobile**: < 768px
- **Tablet**: 768px - 1024px
- **Desktop**: > 1024px

## Максимальная ширина контента

- Стандартная: 1200px
- Большая: 1400px
