const express = require('express');
const { body, validationResult } = require('express-validator');
const { authMiddleware, checkRole } = require('../middleware/auth');
const supabase = require('../config/supabase');

const router = express.Router();

// Get appointments for current user
router.get('/my', authMiddleware, async (req, res) => {
  try {
    let query = supabase
      .from('appointments')
      .select(`
        *,
        services:service_id (name, price, duration_minutes),
        client:client_id (name, phone),
        master:master_id (name, phone)
      `);

    if (req.user.role === 'client') {
      query = query.eq('client_id', req.user.id).order('appointment_date', { ascending: false });
    } else if (req.user.role === 'master') {
      query = query.eq('master_id', req.user.id).order('appointment_date', { ascending: true });
    } else {
      query = query.order('appointment_date', { ascending: false });
    }

    const { data, error } = await query;
    
    if (error) throw error;

    res.json(data || []);
  } catch (error) {
    console.error('Get appointments error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения записей' } });
  }
});

// Create appointment (for authenticated users)
router.post('/', [
  authMiddleware,
  body('master_id').isInt(),
  body('service_id').isInt(),
  body('appointment_date').isISO8601(),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { master_id, service_id, appointment_date, notes } = req.body;

    // Validate that the slot is available
    const appointmentDateTime = new Date(appointment_date);

    // Get service duration
    const { data: service, error: serviceError } = await supabase
      .from('services')
      .select('duration_minutes')
      .eq('id', service_id)
      .single();

    if (serviceError || !service) {
      return res.status(404).json({ error: { message: 'Услуга не найдена' } });
    }

    // Check if master provides this service
    const { data: masterService, error: masterServiceError } = await supabase
      .from('master_services')
      .select('id')
      .eq('master_id', master_id)
      .eq('service_id', service_id)
      .single();

    if (masterServiceError || !masterService) {
      return res.status(400).json({ error: { message: 'Мастер не предоставляет эту услугу' } });
    }

    // Check for conflicting appointments
    const slotEndTime = new Date(appointmentDateTime.getTime() + service.duration_minutes * 60000);
    
    const { data: conflicts, error: conflictError } = await supabase
      .from('appointments')
      .select('id, appointment_date, services:service_id(duration_minutes)')
      .eq('master_id', master_id)
      .gte('appointment_date', appointmentDateTime.toISOString())
      .lt('appointment_date', slotEndTime.toISOString())
      .in('status', ['pending', 'confirmed']);

    if (conflictError) throw conflictError;

    if (conflicts && conflicts.length > 0) {
      return res.status(400).json({ error: { message: 'Этот слот уже занят' } });
    }

    // Create appointment
    const { data, error } = await supabase
      .from('appointments')
      .insert([{
        client_id: req.user.id,
        master_id,
        service_id,
        appointment_date,
        status: 'pending',
        notes: notes || null
      }])
      .select()
      .single();
    
    if (error) throw error;

    res.status(201).json(data);
  } catch (error) {
    console.error('Create appointment error:', error);
    res.status(500).json({ error: { message: 'Ошибка создания записи' } });
  }
});

// Create appointment for guest (without authentication)
router.post('/guest', [
  body('master_id').isInt(),
  body('service_id').isInt(),
  body('appointment_date').isISO8601(),
  body('client_name').trim().notEmpty().withMessage('Имя обязательно'),
  body('client_phone').trim().notEmpty().withMessage('Телефон обязателен'),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { master_id, service_id, appointment_date, client_name, client_phone, notes } = req.body;

    // Validate that the slot is available
    const appointmentDateTime = new Date(appointment_date);

    // Get service duration
    const { data: service, error: serviceError } = await supabase
      .from('services')
      .select('duration_minutes')
      .eq('id', service_id)
      .single();

    if (serviceError || !service) {
      return res.status(404).json({ error: { message: 'Услуга не найдена' } });
    }

    // Check if master provides this service
    const { data: masterService, error: masterServiceError } = await supabase
      .from('master_services')
      .select('id')
      .eq('master_id', master_id)
      .eq('service_id', service_id)
      .single();

    if (masterServiceError || !masterService) {
      return res.status(400).json({ error: { message: 'Мастер не предоставляет эту услугу' } });
    }

    // Check for conflicting appointments
    const slotEndTime = new Date(appointmentDateTime.getTime() + service.duration_minutes * 60000);
    
    const { data: conflicts, error: conflictError } = await supabase
      .from('appointments')
      .select('id, appointment_date, services:service_id(duration_minutes)')
      .eq('master_id', master_id)
      .gte('appointment_date', appointmentDateTime.toISOString())
      .lt('appointment_date', slotEndTime.toISOString())
      .in('status', ['pending', 'confirmed']);

    if (conflictError) throw conflictError;

    if (conflicts && conflicts.length > 0) {
      return res.status(400).json({ error: { message: 'Этот слот уже занят' } });
    }

    // Create or find guest user
    let guestUser;
    const { data: existingUser, error: userFetchError } = await supabase
      .from('users')
      .select('id')
      .eq('phone', client_phone)
      .eq('role', 'client')
      .single();

    if (existingUser) {
      guestUser = existingUser;
    } else {
      // Create new guest user
      const { data: newUser, error: userCreateError } = await supabase
        .from('users')
        .insert([{
          email: `guest_${Date.now()}@temp.com`,
          password_hash: 'guest_user',
          name: client_name,
          phone: client_phone,
          role: 'client'
        }])
        .select()
        .single();

      if (userCreateError) throw userCreateError;
      guestUser = newUser;
    }

    // Create appointment
    const { data, error } = await supabase
      .from('appointments')
      .insert([{
        client_id: guestUser.id,
        master_id,
        service_id,
        appointment_date,
        status: 'pending',
        notes: notes || null
      }])
      .select()
      .single();
    
    if (error) throw error;

    res.status(201).json(data);
  } catch (error) {
    console.error('Create guest appointment error:', error);
    res.status(500).json({ error: { message: 'Ошибка создания записи' } });
  }
});

// Update appointment status
router.patch('/:id/status', authMiddleware, async (req, res) => {
  try {
    const { status } = req.body;

    if (!['pending', 'confirmed', 'completed', 'cancelled'].includes(status)) {
      return res.status(400).json({ error: { message: 'Недопустимый статус' } });
    }

    // Check if user has permission
    const { data: appointment, error: fetchError } = await supabase
      .from('appointments')
      .select('*')
      .eq('id', req.params.id)
      .single();
    
    if (fetchError || !appointment) {
      return res.status(404).json({ error: { message: 'Запись не найдена' } });
    }
    
    if (req.user.role === 'client' && appointment.client_id !== req.user.id) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    if (req.user.role === 'master' && appointment.master_id !== req.user.id) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    const { data, error } = await supabase
      .from('appointments')
      .update({ status, updated_at: new Date().toISOString() })
      .eq('id', req.params.id)
      .select()
      .single();
    
    if (error) throw error;

    res.json(data);
  } catch (error) {
    console.error('Update appointment error:', error);
    res.status(500).json({ error: { message: 'Ошибка обновления записи' } });
  }
});

// Cancel appointment
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const { data: appointment, error: fetchError } = await supabase
      .from('appointments')
      .select('*')
      .eq('id', req.params.id)
      .single();
    
    if (fetchError || !appointment) {
      return res.status(404).json({ error: { message: 'Запись не найдена' } });
    }
    
    if (req.user.role === 'client' && appointment.client_id !== req.user.id) {
      return res.status(403).json({ error: { message: 'Доступ запрещен' } });
    }

    const { data, error } = await supabase
      .from('appointments')
      .update({ status: 'cancelled', updated_at: new Date().toISOString() })
      .eq('id', req.params.id)
      .select()
      .single();
    
    if (error) throw error;

    res.json(data);
  } catch (error) {
    console.error('Cancel appointment error:', error);
    res.status(500).json({ error: { message: 'Ошибка отмены записи' } });
  }
});

module.exports = router;
