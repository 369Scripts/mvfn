const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const rateLimit = require('express-rate-limit');
const config = require('./config');
const errorHandler = require('./middleware/errorHandler');

const healthRoutes = require('./routes/health');
const userRoutes = require('./routes/users');
const progressRoutes = require('./routes/progress');
const communityRoutes = require('./routes/community');

const app = express();

// --- Global middleware ---
app.use(helmet());
app.use(cors({ origin: config.cors.origin, credentials: true }));
app.use(express.json({ limit: '10kb' }));

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: { message: 'Too many requests, please try again later', status: 429 } },
});
app.use(limiter);

// --- Routes ---
app.use('/api/health', healthRoutes);
app.use('/api/users', userRoutes);
app.use('/api/progress', progressRoutes);
app.use('/api/community', communityRoutes);

// --- 404 handler ---
app.use((_req, res) => {
  res.status(404).json({ error: { message: 'Not found', status: 404 } });
});

// --- Error handler ---
app.use(errorHandler);

// --- Start server ---
const PORT = config.port;
app.listen(PORT, () => {
  console.log(`MVFN API running on port ${PORT} [${config.nodeEnv}]`);
});

module.exports = app;
