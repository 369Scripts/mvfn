const { auth } = require('express-oauth2-jwt-bearer');
const config = require('../config');
const pool = require('../db/pool');

// Layer 1: Validate Auth0 JWT (lazy init — requires Auth0 env vars at runtime)
let _checkJwt;
function checkJwt(req, res, next) {
  if (!_checkJwt) {
    if (!config.auth0.issuerBaseURL || !config.auth0.audience) {
      return next(Object.assign(new Error('Auth0 not configured'), { status: 500 }));
    }
    _checkJwt = auth({
      audience: config.auth0.audience,
      issuerBaseURL: config.auth0.issuerBaseURL,
      tokenSigningAlg: 'RS256',
    });
  }
  return _checkJwt(req, res, next);
}

// Layer 2: Find or create user in database from Auth0 token
async function syncUser(req, res, next) {
  try {
    const sub = req.auth.payload.sub;
    const email = req.auth.payload[`${config.auth0.audience}/email`]
      || req.auth.payload.email
      || null;
    const name = req.auth.payload[`${config.auth0.audience}/name`]
      || req.auth.payload.name
      || (email ? email.split('@')[0] : 'User');

    // Look up existing user
    let { rows } = await pool.query(
      'SELECT * FROM users WHERE auth0_sub = $1',
      [sub]
    );

    if (rows.length === 0) {
      // First request — create user
      const handle = name.toLowerCase().replace(/[^a-z0-9]/g, '');
      const result = await pool.query(
        `INSERT INTO users (auth0_sub, email, name, handle)
         VALUES ($1, $2, $3, $4)
         RETURNING *`,
        [sub, email, name, handle]
      );
      rows = result.rows;
    }

    req.user = rows[0];
    next();
  } catch (err) {
    next(err);
  }
}

// Combined middleware stack
const authenticate = [checkJwt, syncUser];

module.exports = { authenticate, checkJwt, syncUser };
