const { Router } = require('express');
const { body, query, param } = require('express-validator');
const { authenticate } = require('../middleware/auth');
const { handleValidationErrors } = require('../middleware/validate');
const { chapterMap } = require('../data/chapters');
const pool = require('../db/pool');

const router = Router();

// --- Helpers ---

function relativeTime(date) {
  const seconds = Math.floor((Date.now() - new Date(date).getTime()) / 1000);
  if (seconds < 60) return 'Just now';
  const minutes = Math.floor(seconds / 60);
  if (minutes < 60) return `${minutes}m ago`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `${hours}h ago`;
  const days = Math.floor(hours / 24);
  if (days < 30) return `${days}d ago`;
  const months = Math.floor(days / 30);
  return `${months}mo ago`;
}

// --- Routes ---

// GET /api/community/posts — feed with likes, comments, user info
router.get(
  '/posts',
  authenticate,
  [
    query('chapter').optional().trim(),
    query('limit').optional().isInt({ min: 1, max: 50 }).toInt(),
    query('offset').optional().isInt({ min: 0 }).toInt(),
    handleValidationErrors,
  ],
  async (req, res, next) => {
    try {
      const limit = req.query.limit || 20;
      const offset = req.query.offset || 0;
      const chapterFilter = req.query.chapter || null;

      // Fetch posts with author info, like count, and current user's like status
      const postsQuery = `
        SELECT
          p.id,
          p.chapter_id,
          p.chapter_title,
          p.text,
          p.created_at,
          u.id AS user_id,
          u.name AS user_name,
          u.handle AS user_handle,
          u.avatar AS user_avatar,
          COUNT(DISTINCT cl.id)::int AS likes,
          BOOL_OR(cl.user_id = $1) AS liked
        FROM community_posts p
        JOIN users u ON p.user_id = u.id
        LEFT JOIN community_likes cl ON cl.post_id = p.id
        ${chapterFilter ? 'WHERE p.chapter_id = $4' : ''}
        GROUP BY p.id, u.id
        ORDER BY p.created_at DESC
        LIMIT $2 OFFSET $3
      `;

      const params = chapterFilter
        ? [req.user.id, limit, offset, chapterFilter]
        : [req.user.id, limit, offset];

      const { rows: posts } = await pool.query(postsQuery, params);

      if (posts.length === 0) {
        return res.json({ posts: [] });
      }

      // Fetch comments for these posts
      const postIds = posts.map(p => p.id);
      const { rows: comments } = await pool.query(
        `SELECT
          cc.id, cc.post_id, cc.text, cc.created_at,
          u.id AS user_id, u.name AS user_name,
          u.handle AS user_handle, u.avatar AS user_avatar
        FROM community_comments cc
        JOIN users u ON cc.user_id = u.id
        WHERE cc.post_id = ANY($1)
        ORDER BY cc.created_at ASC`,
        [postIds]
      );

      // Group comments by post
      const commentsByPost = {};
      for (const c of comments) {
        if (!commentsByPost[c.post_id]) commentsByPost[c.post_id] = [];
        commentsByPost[c.post_id].push({
          id: c.id,
          user: { id: c.user_id, name: c.user_name, handle: c.user_handle, avatar: c.user_avatar },
          text: c.text,
          time: relativeTime(c.created_at),
        });
      }

      // Assemble response
      const result = posts.map(p => ({
        id: p.id,
        user: { id: p.user_id, name: p.user_name, handle: p.user_handle, avatar: p.user_avatar },
        chapterId: p.chapter_id,
        chapterTitle: p.chapter_title,
        text: p.text,
        likes: p.likes,
        liked: p.liked || false,
        time: relativeTime(p.created_at),
        comments: commentsByPost[p.id] || [],
      }));

      res.json({ posts: result });
    } catch (err) {
      next(err);
    }
  }
);

// POST /api/community/posts — create a post
router.post(
  '/posts',
  authenticate,
  [
    body('chapterId').trim().notEmpty().withMessage('chapterId is required'),
    body('text').trim().isLength({ min: 1, max: 2000 }).withMessage('Text must be 1-2000 characters'),
    handleValidationErrors,
  ],
  async (req, res, next) => {
    try {
      const { chapterId, text } = req.body;

      const chapter = chapterMap.get(chapterId);
      if (!chapter) {
        return res.status(400).json({
          error: { message: `Invalid chapter: ${chapterId}`, status: 400 },
        });
      }

      const { rows } = await pool.query(
        `INSERT INTO community_posts (user_id, chapter_id, chapter_title, text)
         VALUES ($1, $2, $3, $4)
         RETURNING *`,
        [req.user.id, chapterId, chapter.title, text]
      );

      const post = rows[0];
      res.status(201).json({
        id: post.id,
        user: { id: req.user.id, name: req.user.name, handle: req.user.handle, avatar: req.user.avatar },
        chapterId: post.chapter_id,
        chapterTitle: post.chapter_title,
        text: post.text,
        likes: 0,
        liked: false,
        time: 'Just now',
        comments: [],
      });
    } catch (err) {
      next(err);
    }
  }
);

// POST /api/community/posts/:postId/like — toggle like
router.post(
  '/posts/:postId/like',
  authenticate,
  [
    param('postId').isUUID(),
    handleValidationErrors,
  ],
  async (req, res, next) => {
    try {
      const { postId } = req.params;

      // Check if already liked
      const { rows: existing } = await pool.query(
        'SELECT id FROM community_likes WHERE post_id = $1 AND user_id = $2',
        [postId, req.user.id]
      );

      if (existing.length > 0) {
        // Unlike
        await pool.query(
          'DELETE FROM community_likes WHERE post_id = $1 AND user_id = $2',
          [postId, req.user.id]
        );
      } else {
        // Like
        await pool.query(
          'INSERT INTO community_likes (post_id, user_id) VALUES ($1, $2)',
          [postId, req.user.id]
        );
      }

      // Return updated count
      const { rows: countRows } = await pool.query(
        'SELECT COUNT(*)::int AS likes FROM community_likes WHERE post_id = $1',
        [postId]
      );

      res.json({
        liked: existing.length === 0,
        likes: countRows[0].likes,
      });
    } catch (err) {
      next(err);
    }
  }
);

// POST /api/community/posts/:postId/comments — add comment
router.post(
  '/posts/:postId/comments',
  authenticate,
  [
    param('postId').isUUID(),
    body('text').trim().isLength({ min: 1, max: 1000 }).withMessage('Comment must be 1-1000 characters'),
    handleValidationErrors,
  ],
  async (req, res, next) => {
    try {
      const { postId } = req.params;
      const { text } = req.body;

      // Verify post exists
      const { rows: postRows } = await pool.query(
        'SELECT id FROM community_posts WHERE id = $1',
        [postId]
      );
      if (postRows.length === 0) {
        return res.status(404).json({
          error: { message: 'Post not found', status: 404 },
        });
      }

      const { rows } = await pool.query(
        `INSERT INTO community_comments (post_id, user_id, text)
         VALUES ($1, $2, $3)
         RETURNING *`,
        [postId, req.user.id, text]
      );

      const comment = rows[0];
      res.status(201).json({
        id: comment.id,
        user: { id: req.user.id, name: req.user.name, handle: req.user.handle, avatar: req.user.avatar },
        text: comment.text,
        time: 'Just now',
      });
    } catch (err) {
      next(err);
    }
  }
);

module.exports = router;
