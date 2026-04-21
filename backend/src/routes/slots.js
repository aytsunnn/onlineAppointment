const express = require('express');
const { body, validationResult } = require('express-validator');
const { authMiddleware, checkRole } = require('../middleware/auth');
const supabase = require('../config/supabase');

const router = express.Router();

// Helper function to generate time slots
function generateTimeSlots(startTime, endTime, durationMinutes, slotInterval = 30) {
  const slots = [];
  const [startHour, startMinute] = startTime.split(':').map(Number);
  const [endHour, endMinute] = endTime.split(':').map(Number);
  
  let currentMinutes = startHour * 60 + startMinute;
  const endMinutes = endHour * 60 + endMinute - durationMinutes;
  
  while (currentMinutes <= endMinutes) {
    const hour = Math.floor(currentMinutes / 60);
    const minute = currentMinutes % 60;
    const timeString = `${String(hour).padStart(2, '0')}:${String(minute).padStart(2, '0')}`;
    slots.push(timeString);
    currentMinutes += slotInterval;
  }
  
  return slots;
}

// Get available slots for a master on a specific date
router.get('/available', authMiddleware, async (req, res) => {
  try {
    const { master_id, service_id, date } = req.query;

    if (!master_id || !service_id || !date) {
      return res.status(400).json({ 
        error: { message: 'Требуются параметры: master_id, service_id, date' } 
      });
    }

    // Get service duration
    const { data: service, error: serviceError } = await supabase
      .from('services')
      .select('duration_minutes')
      .eq('id', service_id)
      .single();

    if (serviceError || !service) {
      return res.status(404).json({ error: { message: 'Услуга не найдена' } });
    }

    // Get day of week (0 = Sunday, 6 = Saturday)
    const requestDate = new Date(date);
    const dayOfWeek = requestDate.getDay();

    // Get master's schedule for this day
    const { data: schedule, error: scheduleError } = await supabase
      .from('master_schedules')
      .select('*')
      .eq('master_id', master_id)
      .eq('day_of_week', dayOfWeek)
      .eq('is_active', true)
      .single();

    if (scheduleError || !schedule) {
      return res.json({ slots: [] }); // No working hours for this day
    }

    // Generate all possible time slots
    const allSlots = generateTimeSlots(
      schedule.start_time,
      schedule.end_time,
      service.duration_minutes
    );

    // Get master's breaks for this date
    const { data: breaks, error: breaksError } = await supabase
      .from('master_breaks')
      .select('*')
      .eq('master_id', master_id)
      .eq('break_date', date);

    // Get existing appointments for this date
    const startOfDay = new Date(date);
    startOfDay.setHours(0, 0, 0, 0);
    const endOfDay = new Date(date);
    endOfDay.setHours(23, 59, 59, 999);

    const { data: appointments, error: appointmentsError } = await supabase
      .from('appointments')
      .select('appointment_date, services:service_id(duration_minutes)')
      .eq('master_id', master_id)
      .gte('appointment_date', startOfDay.toISOString())
      .lte('appointment_date', endOfDay.toISOString())
      .in('status', ['pending', 'confirmed']);

    // Filter out unavailable slots
    const availableSlots = allSlots.filter(slot => {
      const [hour, minute] = slot.split(':').map(Number);
      const slotTime = hour * 60 + minute;
      const slotEndTime = slotTime + service.duration_minutes;

      // Check breaks
      if (breaks && breaks.length > 0) {
        for (const breakItem of breaks) {
          const [breakStartHour, breakStartMinute] = breakItem.start_time.split(':').map(Number);
          const [breakEndHour, breakEndMinute] = breakItem.end_time.split(':').map(Number);
          const breakStart = breakStartHour * 60 + breakStartMinute;
          const breakEnd = breakEndHour * 60 + breakEndMinute;

          // Check if slot overlaps with break
          if (slotTime < breakEnd && slotEndTime > breakStart) {
            return false;
          }
        }
      }

      // Check existing appointments
      if (appointments && appointments.length > 0) {
        for (const appointment of appointments) {
          const appointmentDate = new Date(appointment.appointment_date);
          const appointmentTime = appointmentDate.getHours() * 60 + appointmentDate.getMinutes();
          const appointmentEndTime = appointmentTime + (appointment.services?.duration_minutes || 0);

          // Check if slot overlaps with appointment
          if (slotTime < appointmentEndTime && slotEndTime > appointmentTime) {
            return false;
          }
        }
      }

      return true;
    });

    res.json({ slots: availableSlots });
  } catch (error) {
    console.error('Get available slots error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения доступных слотов' } });
  }
});

// Get master's schedule (for master/admin)
router.get('/schedule/:master_id', authMiddleware, async (req, res) => {
  try {
    const { master_id } = req.params;

    // Check permissions
    if (req.user.role === 'master' && req.user.id !== parseInt(master_id)) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    const { data: schedules, error } = await supabase
      .from('master_schedules')
      .select('*')
      .eq('master_id', master_id)
      .order('day_of_week');

    if (error) throw error;

    res.json(schedules || []);
  } catch (error) {
    console.error('Get schedule error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения расписания' } });
  }
});

// Create or update master's schedule (master/admin only)
router.post('/schedule', [
  authMiddleware,
  body('master_id').isInt(),
  body('day_of_week').isInt({ min: 0, max: 6 }),
  body('start_time').matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/),
  body('end_time').matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { master_id, day_of_week, start_time, end_time, is_active } = req.body;

    // Check permissions
    if (req.user.role === 'master' && req.user.id !== master_id) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    // Upsert schedule
    const { data, error } = await supabase
      .from('master_schedules')
      .upsert({
        master_id,
        day_of_week,
        start_time,
        end_time,
        is_active: is_active !== undefined ? is_active : true
      }, {
        onConflict: 'master_id,day_of_week'
      })
      .select()
      .single();

    if (error) throw error;

    res.status(201).json(data);
  } catch (error) {
    console.error('Create schedule error:', error);
    res.status(500).json({ error: { message: 'Ошибка создания расписания' } });
  }
});

// Add master break/time off
router.post('/breaks', [
  authMiddleware,
  body('master_id').isInt(),
  body('break_date').isDate(),
  body('start_time').matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/),
  body('end_time').matches(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { master_id, break_date, start_time, end_time, reason } = req.body;

    // Check permissions
    if (req.user.role === 'master' && req.user.id !== master_id) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    const { data, error } = await supabase
      .from('master_breaks')
      .insert([{
        master_id,
        break_date,
        start_time,
        end_time,
        reason: reason || null
      }])
      .select()
      .single();

    if (error) throw error;

    res.status(201).json(data);
  } catch (error) {
    console.error('Create break error:', error);
    res.status(500).json({ error: { message: 'Ошибка создания перерыва' } });
  }
});

// Get master services
router.get('/master-services/:master_id', authMiddleware, async (req, res) => {
  try {
    const { master_id } = req.params;

    const { data, error } = await supabase
      .from('master_services')
      .select(`
        id,
        services:service_id (
          id,
          name,
          description,
          price,
          duration_minutes,
          image_url,
          category
        )
      `)
      .eq('master_id', master_id);

    if (error) throw error;

    // Flatten the response
    const services = data.map(item => item.services);

    res.json(services || []);
  } catch (error) {
    console.error('Get master services error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения услуг мастера' } });
  }
});

// Add service to master
router.post('/master-services', [
  authMiddleware,
  body('master_id').isInt(),
  body('service_id').isInt(),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { master_id, service_id } = req.body;

    // Check permissions
    if (req.user.role === 'master' && req.user.id !== master_id) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    const { data, error } = await supabase
      .from('master_services')
      .insert([{ master_id, service_id }])
      .select()
      .single();

    if (error) {
      if (error.code === '23505') { // Unique violation
        return res.status(400).json({ error: { message: 'Услуга уже добавлена' } });
      }
      throw error;
    }

    res.status(201).json(data);
  } catch (error) {
    console.error('Add master service error:', error);
    res.status(500).json({ error: { message: 'Ошибка добавления услуги' } });
  }
});

// Get masters by service
router.get('/masters-by-service/:service_id', authMiddleware, async (req, res) => {
  try {
    const { service_id } = req.params;

    const { data, error } = await supabase
      .from('master_services')
      .select(`
        master:master_id (
          id,
          name,
          phone,
          photo_url
        )
      `)
      .eq('service_id', service_id);

    if (error) throw error;

    // Flatten the response
    const masters = data.map(item => item.master);

    res.json(masters || []);
  } catch (error) {
    console.error('Get masters by service error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения мастеров' } });
  }
});

module.exports = router;
