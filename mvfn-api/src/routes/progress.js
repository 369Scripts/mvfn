const { Router } = require('express');
const { authenticate } = require('../middleware/auth');
const { validChapterIds } = require('../data/chapters');
const pool = require('../db/pool');

const router = Router();

// GET /api/progress — list completed chapter IDs
router.get('/', authenticate, async (req, res, next) => {
  try {
    const { rows } = await pool.query(
      'SELECT chapter_id FROM lesson_progress WHERE user_id = $1 ORDER BY completed_at',
      [req.user.id]
    );
    res.json({ completed: rows.map(r => r.chapter_id) });
  } catch (err) {
    next(err);
  }
});

// POST /api/progress/:chapterId — mark chapter as completed
router.post('/:chapterId', authenticate, async (req, res, next) => {
  try {
    const { chapterId } = req.params;

    if (!validChapterIds.has(chapterId)) {
      return res.status(400).json({
        error: { message: `Invalid chapter: ${chapterId}`, status: 400 },
      });
    }

    // Upsert — idempotent
    await pool.query(
      `INSERT INTO lesson_progress (user_id, chapter_id)
       VALUES ($1, $2)
       ON CONFLICT (user_id, chapter_id) DO NOTHING`,
      [req.user.id, chapterId]
    );

    // Return full updated list
    const { rows } = await pool.query(
      'SELECT chapter_id FROM lesson_progress WHERE user_id = $1 ORDER BY completed_at',
      [req.user.id]
    );
    res.json({ completed: rows.map(r => r.chapter_id) });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
