-- Скрипт для заполнения базы данных тестовыми данными
-- Выполните этот скрипт после supabase_schedule_schema.sql

-- ============================================
-- 1. СОЗДАНИЕ ТЕСТОВЫХ ПОЛЬЗОВАТЕЛЕЙ
-- ============================================

-- Проверяем, есть ли уже пользователи
DO $$
BEGIN
  -- Создаем мастеров, если их еще нет
  IF NOT EXISTS (SELECT 1 FROM users WHERE email = 'master1@test.com') THEN
    INSERT INTO users (email, password_hash, name, phone, role, photo_url)
    VALUES 
      ('master1@test.com', '$2a$10$xQZ9J9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9', 'Анна Иванова', '+7 (999) 111-11-11', 'master', 'https://i.pravatar.cc/150?img=1'),
      ('master2@test.com', '$2a$10$xQZ9J9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9', 'Мария Петрова', '+7 (999) 222-22-22', 'master', 'https://i.pravatar.cc/150?img=5'),
      ('master3@test.com', '$2a$10$xQZ9J9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9', 'Елена Сидорова', '+7 (999) 333-33-33', 'master', 'https://i.pravatar.cc/150?img=9');
  END IF;

  -- Создаем клиента для тестирования, если его еще нет
  IF NOT EXISTS (SELECT 1 FROM users WHERE email = 'client@test.com') THEN
    INSERT INTO users (email, password_hash, name, phone, role)
    VALUES ('client@test.com', '$2a$10$xQZ9J9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9Z9', 'Тестовый Клиент', '+7 (999) 999-99-99', 'client');
  END IF;
END $$;

-- ============================================
-- 2. СОЗДАНИЕ УСЛУГ
-- ============================================

-- Проверяем и создаем услуги
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM services WHERE name = 'Стрижка женская') THEN
    INSERT INTO services (name, description, price, duration_minutes, category, is_active)
    VALUES 
      ('Стрижка женская', 'Профессиональная женская стрижка любой сложности', 1500.00, 60, 'Стрижки', true),
      ('Стрижка мужская', 'Классическая мужская стрижка', 800.00, 30, 'Стрижки', true),
      ('Окрашивание волос', 'Окрашивание волос профессиональными красками', 3500.00, 120, 'Окрашивание', true),
      ('Укладка', 'Профессиональная укладка волос', 1200.00, 45, 'Укладки', true),
      ('Маникюр', 'Классический маникюр с покрытием', 1000.00, 60, 'Маникюр', true),
      ('Педикюр', 'Классический педикюр с покрытием', 1500.00, 90, 'Педикюр', true),
      ('Массаж лица', 'Расслабляющий массаж лица', 2000.00, 45, 'Массаж', true),
      ('Чистка лица', 'Глубокая чистка лица', 2500.00, 60, 'Уход за лицом', true);
  END IF;
END $$;

-- ============================================
-- 3. НАСТРОЙКА РАСПИСАНИЯ МАСТЕРОВ
-- ============================================

-- Получаем ID мастеров
DO $$
DECLARE
  master1_id INT;
  master2_id INT;
  master3_id INT;
BEGIN
  SELECT id INTO master1_id FROM users WHERE email = 'master1@test.com';
  SELECT id INTO master2_id FROM users WHERE email = 'master2@test.com';
  SELECT id INTO master3_id FROM users WHERE email = 'master3@test.com';

  -- Расписание для Мастера 1 (Анна) - работает Пн-Пт с 9:00 до 18:00
  INSERT INTO master_schedules (master_id, day_of_week, start_time, end_time, is_active)
  VALUES 
    (master1_id, 1, '09:00', '18:00', true), -- Понедельник
    (master1_id, 2, '09:00', '18:00', true), -- Вторник
    (master1_id, 3, '09:00', '18:00', true), -- Среда
    (master1_id, 4, '09:00', '18:00', true), -- Четверг
    (master1_id, 5, '09:00', '18:00', true)  -- Пятница
  ON CONFLICT (master_id, day_of_week) DO NOTHING;

  -- Расписание для Мастера 2 (Мария) - работает Пн-Сб с 10:00 до 19:00
  INSERT INTO master_schedules (master_id, day_of_week, start_time, end_time, is_active)
  VALUES 
    (master2_id, 1, '10:00', '19:00', true), -- Понедельник
    (master2_id, 2, '10:00', '19:00', true), -- Вторник
    (master2_id, 3, '10:00', '19:00', true), -- Среда
    (master2_id, 4, '10:00', '19:00', true), -- Четверг
    (master2_id, 5, '10:00', '19:00', true), -- Пятница
    (master2_id, 6, '10:00', '17:00', true)  -- Суббота
  ON CONFLICT (master_id, day_of_week) DO NOTHING;

  -- Расписание для Мастера 3 (Елена) - работает Вт-Сб с 11:00 до 20:00
  INSERT INTO master_schedules (master_id, day_of_week, start_time, end_time, is_active)
  VALUES 
    (master3_id, 2, '11:00', '20:00', true), -- Вторник
    (master3_id, 3, '11:00', '20:00', true), -- Среда
    (master3_id, 4, '11:00', '20:00', true), -- Четверг
    (master3_id, 5, '11:00', '20:00', true), -- Пятница
    (master3_id, 6, '11:00', '18:00', true)  -- Суббота
  ON CONFLICT (master_id, day_of_week) DO NOTHING;
END $$;

-- ============================================
-- 4. ДОБАВЛЕНИЕ ПЕРЕРЫВОВ (ОБЕДЕННОЕ ВРЕМЯ)
-- ============================================

DO $$
DECLARE
  master1_id INT;
  master2_id INT;
  master3_id INT;
  current_date DATE := CURRENT_DATE;
  i INT;
BEGIN
  SELECT id INTO master1_id FROM users WHERE email = 'master1@test.com';
  SELECT id INTO master2_id FROM users WHERE email = 'master2@test.com';
  SELECT id INTO master3_id FROM users WHERE email = 'master3@test.com';

  -- Добавляем обеденные перерывы на следующие 30 дней
  FOR i IN 0..30 LOOP
    -- Обед для Мастера 1: 13:00-14:00
    INSERT INTO master_breaks (master_id, break_date, start_time, end_time, reason)
    VALUES (master1_id, current_date + i, '13:00', '14:00', 'Обеденный перерыв')
    ON CONFLICT DO NOTHING;

    -- Обед для Мастера 2: 14:00-15:00
    INSERT INTO master_breaks (master_id, break_date, start_time, end_time, reason)
    VALUES (master2_id, current_date + i, '14:00', '15:00', 'Обеденный перерыв')
    ON CONFLICT DO NOTHING;

    -- Обед для Мастера 3: 15:00-16:00
    INSERT INTO master_breaks (master_id, break_date, start_time, end_time, reason)
    VALUES (master3_id, current_date + i, '15:00', '16:00', 'Обеденный перерыв')
    ON CONFLICT DO NOTHING;
  END LOOP;
END $$;

-- ============================================
-- 5. СВЯЗЫВАНИЕ МАСТЕРОВ С УСЛУГАМИ
-- ============================================

DO $$
DECLARE
  master1_id INT;
  master2_id INT;
  master3_id INT;
  current_service_id INT;
BEGIN
  SELECT id INTO master1_id FROM users WHERE email = 'master1@test.com';
  SELECT id INTO master2_id FROM users WHERE email = 'master2@test.com';
  SELECT id INTO master3_id FROM users WHERE email = 'master3@test.com';

  -- Мастер 1 (Анна) - специалист по стрижкам и укладкам
  FOR current_service_id IN 
    SELECT id FROM services WHERE name IN ('Стрижка женская', 'Стрижка мужская', 'Укладка')
  LOOP
    INSERT INTO master_services (master_id, service_id)
    VALUES (master1_id, current_service_id)
    ON CONFLICT (master_id, service_id) DO NOTHING;
  END LOOP;

  -- Мастер 2 (Мария) - специалист по окрашиванию и уходу за лицом
  FOR current_service_id IN 
    SELECT id FROM services WHERE name IN ('Окрашивание волос', 'Стрижка женская', 'Массаж лица', 'Чистка лица')
  LOOP
    INSERT INTO master_services (master_id, service_id)
    VALUES (master2_id, current_service_id)
    ON CONFLICT (master_id, service_id) DO NOTHING;
  END LOOP;

  -- Мастер 3 (Елена) - специалист по маникюру и педикюру
  FOR current_service_id IN 
    SELECT id FROM services WHERE name IN ('Маникюр', 'Педикюр', 'Массаж лица')
  LOOP
    INSERT INTO master_services (master_id, service_id)
    VALUES (master3_id, current_service_id)
    ON CONFLICT (master_id, service_id) DO NOTHING;
  END LOOP;
END $$;

-- ============================================
-- 6. СОЗДАНИЕ ТЕСТОВЫХ ЗАПИСЕЙ
-- ============================================

DO $$
DECLARE
  client_id INT;
  master1_id INT;
  master2_id INT;
  service1_id INT;
  service2_id INT;
BEGIN
  SELECT id INTO client_id FROM users WHERE email = 'client@test.com';
  SELECT id INTO master1_id FROM users WHERE email = 'master1@test.com';
  SELECT id INTO master2_id FROM users WHERE email = 'master2@test.com';
  SELECT id INTO service1_id FROM services WHERE name = 'Стрижка женская';
  SELECT id INTO service2_id FROM services WHERE name = 'Маникюр';

  -- Создаем несколько тестовых записей на будущее
  INSERT INTO appointments (client_id, master_id, service_id, appointment_date, status, notes)
  VALUES 
    (client_id, master1_id, service1_id, CURRENT_DATE + INTERVAL '2 days' + TIME '10:00', 'confirmed', 'Тестовая запись 1'),
    (client_id, master2_id, service2_id, CURRENT_DATE + INTERVAL '3 days' + TIME '14:00', 'pending', 'Тестовая запись 2')
  ON CONFLICT DO NOTHING;
END $$;

-- ============================================
-- ПРОВЕРКА РЕЗУЛЬТАТОВ
-- ============================================

-- Вывод статистики
SELECT 
  'Пользователи' as table_name,
  COUNT(*) as count,
  COUNT(*) FILTER (WHERE role = 'master') as masters,
  COUNT(*) FILTER (WHERE role = 'client') as clients
FROM users
UNION ALL
SELECT 
  'Услуги' as table_name,
  COUNT(*) as count,
  COUNT(*) FILTER (WHERE is_active = true) as active,
  NULL
FROM services
UNION ALL
SELECT 
  'Расписания мастеров' as table_name,
  COUNT(*) as count,
  COUNT(DISTINCT master_id) as unique_masters,
  NULL
FROM master_schedules
UNION ALL
SELECT 
  'Перерывы' as table_name,
  COUNT(*) as count,
  COUNT(DISTINCT master_id) as unique_masters,
  NULL
FROM master_breaks
UNION ALL
SELECT 
  'Связи мастер-услуга' as table_name,
  COUNT(*) as count,
  COUNT(DISTINCT master_id) as unique_masters,
  NULL
FROM master_services
UNION ALL
SELECT 
  'Записи' as table_name,
  COUNT(*) as count,
  COUNT(*) FILTER (WHERE status = 'confirmed') as confirmed,
  COUNT(*) FILTER (WHERE status = 'pending') as pending
FROM appointments;

-- Вывод информации о мастерах и их услугах
SELECT 
  u.name as master_name,
  u.email,
  COUNT(DISTINCT ms.service_id) as services_count,
  COUNT(DISTINCT msch.day_of_week) as working_days,
  STRING_AGG(DISTINCT s.name, ', ') as services
FROM users u
LEFT JOIN master_services ms ON u.id = ms.master_id
LEFT JOIN services s ON ms.service_id = s.id
LEFT JOIN master_schedules msch ON u.id = msch.master_id
WHERE u.role = 'master'
GROUP BY u.id, u.name, u.email
ORDER BY u.name;

-- Успешное завершение
SELECT '✅ База данных успешно заполнена тестовыми данными!' as message;
SELECT '📝 Тестовые учетные данные:' as info;
SELECT 'Мастер 1: master1@test.com / password' as credentials
UNION ALL SELECT 'Мастер 2: master2@test.com / password'
UNION ALL SELECT 'Мастер 3: master3@test.com / password'
UNION ALL SELECT 'Клиент: client@test.com / password';
