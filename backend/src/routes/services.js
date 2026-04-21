const express = require('express');
const { body, validationResult } = require('express-validator');
const { authMiddleware, checkRole } = require('../middleware/auth');
const supabase = require('../config/supabase');

const router = express.Router();

// Get all services
router.get('/', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('services')
      .select('*')
      .eq('is_active', true)
      .order('created_at', { ascending: false });
    
    if (error) throw error;
    
    res.json(data || []);
  } catch (error) {
    console.error('Get services error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения услуг' } });
  }
});

// Get service by ID
router.get('/:id', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('services')
      .select('*')
      .eq('id', req.params.id)
      .single();
    
    if (error) {
      if (error.code === 'PGRST116') {
        return res.status(404).json({ error: { message: 'Услуга не найдена' } });
      }
      throw error;
    }

    res.json(data);
  } catch (error) {
    console.error('Get service error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения услуги' } });
  }
});

// Create service (admin only)
router.post('/', [
  authMiddleware,
  checkRole('admin'),
  body('name').trim().notEmpty(),
  body('price').isFloat({ min: 0 }),
  body('duration_minutes').isInt({ min: 1 }),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { name, description, price, duration_minutes, image_url, category } = req.body;

    const { data, error } = await supabase
      .from('services')
      .insert([{
        name,
        description: description || null,
        price,
        duration_minutes,
        image_url: image_url || null,
        category: category || null
      }])
      .select()
      .single();
    
    if (error) throw error;

    res.status(201).json(data);
  } catch (error) {
    console.error('Create service error:', error);
    res.status(500).json({ error: { message: 'Ошибка создания услуги' } });
  }
});

// Update service (admin only)
router.put('/:id', [
  authMiddleware,
  checkRole('admin'),
], async (req, res) => {
  try {
    const { name, description, price, duration_minutes, image_url, category, is_active } = req.body;

    const { data, error } = await supabase
      .from('services')
      .update({
        name,
        description,
        price,
        duration_minutes,
        image_url,
        category,
        is_active
      })
      .eq('id', req.params.id)
      .select()
      .single();

    if (error) {
      if (error.code === 'PGRST116') {
        return res.status(404).json({ error: { message: 'Услуга не найдена' } });
      }
      throw error;
    }

    res.json(data);
  } catch (error) {
    console.error('Update service error:', error);
    res.status(500).json({ error: { message: 'Ошибка обновления услуги' } });
  }
});

// Delete service (admin only)
router.delete('/:id', [
  authMiddleware,
  checkRole('admin'),
], async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('services')
      .delete()
      .eq('id', req.params.id)
      .select()
      .single();

    if (error) {
      if (error.code === 'PGRST116') {
        return res.status(404).json({ error: { message: 'Услуга не найдена' } });
      }
      throw error;
    }

    res.json({ message: 'Услуга удалена' });
  } catch (error) {
    console.error('Delete service error:', error);
    res.status(500).json({ error: { message: 'Ошибка удаления услуги' } });
  }
});

module.exports = router;
