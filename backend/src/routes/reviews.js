const express = require('express');
const { body, validationResult } = require('express-validator');
const { authMiddleware } = require('../middleware/auth');
const supabase = require('../config/supabase');

const router = express.Router();

// Get reviews for a master
router.get('/master/:masterId', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('reviews')
      .select(`
        *,
        client:client_id (name)
      `)
      .eq('master_id', req.params.masterId)
      .order('created_at', { ascending: false });

    if (error) throw error;

    res.json(data || []);
  } catch (error) {
    console.error('Get reviews error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения отзывов' } });
  }
});

// Get average rating for a master
router.get('/master/:masterId/rating', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('reviews')
      .select('rating')
      .eq('master_id', req.params.masterId);

    if (error) throw error;

    const reviews = data || [];
    const totalReviews = reviews.length;
    const averageRating = totalReviews > 0
      ? (reviews.reduce((sum, r) => sum + r.rating, 0) / totalReviews).toFixed(2)
      : 0;

    res.json({
      average_rating: averageRating,
      total_reviews: totalReviews
    });
  } catch (error) {
    console.error('Get rating error:', error);
    res.status(500).json({ error: { message: 'Ошибка получения рейтинга' } });
  }
});

// Create review
router.post('/', [
  authMiddleware,
  body('master_id').isInt(),
  body('appointment_id').isInt(),
  body('rating').isInt({ min: 1, max: 5 }),
], async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { master_id, appointment_id, rating, comment } = req.body;

    // Check if appointment exists and belongs to user
    const { data: appointment, error: aptError } = await supabase
      .from('appointments')
      .select('*')
      .eq('id', appointment_id)
      .eq('client_id', req.user.id)
      .eq('status', 'completed')
      .single();

    if (aptError || !appointment) {
      return res.status(400).json({ error: { message: 'Запись не найдена или не завершена' } });
    }

    // Check if review already exists
    const { data: existingReview } = await supabase
      .from('reviews')
      .select('*')
      .eq('appointment_id', appointment_id)
      .single();

    if (existingReview) {
      return res.status(400).json({ error: { message: 'Отзыв уже оставлен' } });
    }

    const { data, error } = await supabase
      .from('reviews')
      .insert([{
        client_id: req.user.id,
        master_id,
        appointment_id,
        rating,
        comment: comment || null
      }])
      .select()
      .single();

    if (error) throw error;

    res.status(201).json(data);
  } catch (error) {
    console.error('Create review error:', error);
    res.status(500).json({ error: { message: 'Ошибка создания отзыва' } });
  }
});

module.exports = router;
