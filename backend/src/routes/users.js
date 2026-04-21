const express = require('express');
const { authMiddleware } = require('../middleware/auth');
const supabase = require('../config/supabase');

const router = express.Router();

// Get current user
router.get('/me', authMiddleware, async (req, res) => {
  try {
    const { data: user, error } = await supabase
      .from('users')
      .select('id, email, name, phone, photo_url, role, created_at')
      .eq('id', req.user.id)
      .single();

    if (error || !user) {
      return res.status(404).json({ error: { message: 'Пользователь не найден' } });
    }

    res.json(user);
  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения данных пользователя' } });
  }
});

// Get all masters
router.get('/masters', authMiddleware, async (req, res) => {
  try {
    const { data: masters, error } = await supabase
      .from('users')
      .select('id, name, phone, photo_url')
      .eq('role', 'master');

    if (error) throw error;

    res.json(masters || []);
  } catch (error) {
    console.error('Get masters error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения списка мастеров' } });
  }
});

module.exports = router;
