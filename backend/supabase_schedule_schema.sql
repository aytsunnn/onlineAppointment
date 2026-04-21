-- Master Schedule Schema
-- Добавление таблиц для управления расписанием мастеров

-- Master working hours table (рабочие часы мастеров)
CREATE TABLE IF NOT EXISTS master_schedules (
  id SERIAL PRIMARY KEY,
  master_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  day_of_week INTEGER NOT NULL CHECK (day_of_week >= 0 AND day_of_week <= 6), -- 0 = Воскресенье, 6 = Суббота
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(master_id, day_of_week)
);

-- Master breaks/time off (перерывы и выходные)
CREATE TABLE IF NOT EXISTS master_breaks (
  id SERIAL PRIMARY KEY,
  master_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  break_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  reason VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Master services (связь мастеров с услугами, которые они предоставляют)
CREATE TABLE IF NOT EXISTS master_services (
  id SERIAL PRIMARY KEY,
  master_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  service_id INTEGER NOT NULL REFERENCES services(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(master_id, service_id)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_master_schedules_master ON master_schedules(master_id);
CREATE INDEX IF NOT EXISTS idx_master_breaks_master ON master_breaks(master_id);
CREATE INDEX IF NOT EXISTS idx_master_breaks_date ON master_breaks(break_date);
CREATE INDEX IF NOT EXISTS idx_master_services_master ON master_services(master_id);
CREATE INDEX IF NOT EXISTS idx_master_services_service ON master_services(service_id);

-- Disable RLS
ALTER TABLE master_schedules DISABLE ROW LEVEL SECURITY;
ALTER TABLE master_breaks DISABLE ROW LEVEL SECURITY;
ALTER TABLE master_services DISABLE ROW LEVEL SECURITY;

-- Success message
SELECT 'Master schedule schema created successfully!' as message;
