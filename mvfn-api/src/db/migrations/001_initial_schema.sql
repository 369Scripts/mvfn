-- 001_initial_schema.sql
-- MVFN Phase 1 — users, lesson progress, community

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ─────────────────────────────────────────────
-- USERS (synced from Auth0)
-- ─────────────────────────────────────────────
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth0_sub       VARCHAR(255) NOT NULL UNIQUE,
    email           VARCHAR(255),
    name            VARCHAR(255) NOT NULL,
    handle          VARCHAR(100) NOT NULL,
    avatar          VARCHAR(10) DEFAULT '🌱',
    bio             TEXT DEFAULT '',
    lang            VARCHAR(5) DEFAULT 'en',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_auth0_sub ON users(auth0_sub);
CREATE INDEX idx_users_handle ON users(handle);

-- ─────────────────────────────────────────────
-- LESSON PROGRESS
-- ─────────────────────────────────────────────
CREATE TABLE lesson_progress (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    chapter_id      VARCHAR(100) NOT NULL,
    completed_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, chapter_id)
);

CREATE INDEX idx_progress_user ON lesson_progress(user_id);

-- ─────────────────────────────────────────────
-- COMMUNITY POSTS
-- ─────────────────────────────────────────────
CREATE TABLE community_posts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    chapter_id      VARCHAR(100) NOT NULL,
    chapter_title   VARCHAR(255) NOT NULL,
    text            TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_posts_created ON community_posts(created_at DESC);
CREATE INDEX idx_posts_chapter ON community_posts(chapter_id);

-- ─────────────────────────────────────────────
-- COMMUNITY LIKES (one per user per post)
-- ─────────────────────────────────────────────
CREATE TABLE community_likes (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id         UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(post_id, user_id)
);

CREATE INDEX idx_likes_post ON community_likes(post_id);

-- ─────────────────────────────────────────────
-- COMMUNITY COMMENTS
-- ─────────────────────────────────────────────
CREATE TABLE community_comments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id         UUID NOT NULL REFERENCES community_posts(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    text            TEXT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_comments_post ON community_comments(post_id);
