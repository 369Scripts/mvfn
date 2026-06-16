const { Router } = require('express');
const { body } = require('express-validator');
const { authenticate } = require('../middleware/auth');
const { handleValidationErrors } = require('../middleware/validate');
const pool = require('../db/pool');

const router = Router();

// GET /api/users/me — current user profile
router.get('/me', authenticate, (req, res) => {
  const { id, name, handle, avatar, bio, lang, email, created_at } = req.user;
  res.json({ id, name, handle, avatar, bio, lang, email, created_at });
});

// PATCH /api/users/me — update profile
router.patch(
  '/me',
  authenticate,
  [
    body('name').optional().trim().isLength({ min: 1, max: 255 }),
    body('handle').optional().trim().isLength({ min: 1, max: 100 })
      .matches(/^[a-z0-9]+$/).withMessage('Handle must be lowercase alphanumeric'),
    body('avatar').optional().isLength({ max: 10 }),
    body('bio').optional().isLength({ max: 500 }),
    body('lang').optional().isIn(['en', 'es', 'jam']),
    handleValidationErrors,
  ],
  async (req, res, next) => {
    try {
      const fields = [];
      const values = [];
      let paramIndex = 1;

      for (const key of ['name', 'handle', 'avatar', 'bio', 'lang']) {
        if (req.body[key] !== undefined) {
          fields.push(`${key} = $${paramIndex}`);
          values.push(req.body[key]);
          paramIndex++;
        }
      }

      if (fields.length === 0) {
        return res.json(req.user);
      }

      fields.push(`updated_at = NOW()`);
      values.push(req.user.id);

      const { rows } = await pool.query(
        `UPDATE users SET ${fields.join(', ')} WHERE id = $${paramIndex} RETURNING *`,
        values
      );

      const user = rows[0];
      res.json({
        id: user.id,
        name: user.name,
        handle: user.handle,
        avatar: user.avatar,
        bio: user.bio,
        lang: user.lang,
        email: user.email,
        created_at: user.created_at,
      });
    } catch (err) {
      if (err.code === '23505' && err.constraint?.includes('handle')) {
        return res.status(409).json({
          error: { message: 'Handle already taken', status: 409 },
        });
      }
      next(err);
    }
  }
);

module.exports = router;
