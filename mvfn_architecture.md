# MVFN — Moral Value Foundation Network
## Platform Architecture

> *"Moral is the Leader"* — A teaching platform for moral growth, oneness, and community.

---

## Architecture Overview

```
MVFN Platform
│
├── Layer 1 — Frontend (React App)
├── Layer 2 — Identity & Auth
├── Layer 3 — Learning Engine
├── Layer 4 — Moral Scenario Engine
├── Layer 5 — Backend / API
├── Layer 6 — Storage
└── Layer 7 — Security
```

---

## Layer 1 — Frontend (React + Vite)

```
Frontend
│
├── Dashboard
│   ├── XP & Level Display
│   ├── Moral Alignment Score (MAS)
│   ├── Lesson Progress (0/20)
│   └── Streak Counter
│
├── Learn
│   ├── 20 Moral Pillar Lessons
│   ├── Time-Lock UI             — enforces min session time before quiz
│   └── Certificate Claim        — issued on verified course completion
│
├── Scenarios
│   ├── Moral Dilemma Player     — ethical scenario engine
│   ├── MAS Meter                — alignment score + level preview
│   └── Daily Check-In           — streak bonus XP
│
├── Community
│   ├── Moral Community Feed
│   ├── Pillar Tags (Order, Integrity…)
│   ├── Content Moderation Panel — report / flag posts
│   └── Educator Portal          — submit courses for review
│
├── Network
│   ├── Connections & Mentorship
│   └── Peer Teaching Rewards    — XP bonus per mentoring session
│
└── Profile
    ├── Certificate Badge Collection
    ├── MAS History Graph
    └── XP Balance & Activity Log
```

---

## Layer 2 — Identity & Auth

```
Identity & Auth
│
├── Email / Password Auth
│   ├── Sign up, log in, password reset
│   └── Email verification
│
├── Guest Session
│   └── localStorage progress, prompts account creation
│
├── Social Login (future)
│   └── Google OAuth
│
└── Session Management
    ├── JWT access tokens
    └── Refresh token rotation
```

---

## Layer 3 — Learning Engine

```
Learning Engine
│
├── Course Content
│   ├── 20 Moral Pillar lessons (text, video refs, reflection prompts)
│   └── Stored in CMS / database
│
├── Time-Lock Service                 [anti-cheat]
│   ├── Server-side session timer per lesson
│   └── Minimum read time enforced before quiz unlocks
│
├── Question Pool Engine              [anti-cheat]
│   ├── 50+ questions per lesson
│   └── Randomized per-user selection each attempt
│
├── Completion Oracle
│   ├── Validates quiz score server-side (≥75% to pass)
│   └── Issues digital certificate on completion
│
└── Educator Submission Queue
    ├── Community-created course submissions
    └── Pending admin review for approval
```

---

## Layer 4 — Moral Scenario Engine

```
Moral Scenario Engine
│
├── Scenario Library
│   ├── 300+ ethical dilemmas
│   ├── Tagged by moral pillar (Integrity, Vision, Order…)
│   └── Difficulty levels: Foundation → Advanced
│
├── Decision Engine
│   ├── Records player choices per scenario
│   ├── Maps choices to MAS delta values (+/- points)
│   │
│   ├── MAS Calculator
│   │   ├── Weighted scoring: choice + consistency + pillar alignment
│   │   └── MAS range: 0–100
│   │
│   └── Consistency Tracker
│       └── Rewards coherent moral reasoning across sessions
│
├── XP Reward Engine
│   ├── MAS 0–33   → 1.0x XP rate
│   ├── MAS 34–66  → 1.5x XP rate
│   └── MAS 67–100 → 2.0x XP rate
│
├── Daily Check-In System
│   ├── Base XP per day
│   └── Streak bonus: +XP per consecutive day (cap: 30 days)
│
└── Leaderboard Service
    ├── MAS rankings by pillar
    └── Top moral reasoners — weekly + all-time
```

---

## Layer 5 — Backend / API

```
Backend / API Layer
│
├── REST API
│   ├── Node.js + Express
│   └── Serves all frontend data requests
│
├── Auth Service
│   ├── JWT issuance + refresh
│   └── Password hashing (bcrypt)
│
├── Notification Service
│   ├── Email: course completion, streak reminders
│   └── In-app: likes, comments, new lessons
│
├── Analytics Service
│   ├── MAS trends across user base
│   ├── Course completion rates per pillar
│   └── Community engagement metrics
│
├── Certificate Service
│   ├── Generates signed PDF certificate on course completion
│   └── Public verification endpoint (verify by certificate ID)
│
├── B2B API                           [future revenue stream]
│   ├── API key access for institutions / employers
│   ├── Input: user ID or certificate ID
│   └── Output: credential report (courses completed + MAS score)
│
└── i18n Service
    └── US / JM / ES language routing
```

---

## Layer 6 — Storage

```
Storage Layer
│
├── PostgreSQL
│   ├── User accounts + profiles
│   ├── Lesson progress + quiz history
│   ├── MAS history per user
│   ├── Community posts + reflections
│   ├── Certificates issued
│   └── Educator submissions queue
│
├── Redis Cache
│   ├── Session data
│   ├── Leaderboard state (refresh every 5 min)
│   └── Rate limiting per user
│
└── Object Storage (S3-compatible)
    ├── Course media assets (images, video refs)
    ├── Generated certificate PDFs
    └── Profile avatars / uploads
```

---

## Layer 7 — Security

```
Security
│
├── Auth Hardening
│   ├── Rate limiting on login / signup endpoints
│   ├── Account lockout after failed attempts
│   └── Email verification required before full access
│
├── Anti-Cheat
│   ├── Server-side quiz validation (answers never trusted from client)
│   ├── Time-lock enforcement server-side
│   └── Answer speed monitoring (too fast = flag)
│
├── Content Moderation
│   ├── Community post reporting system
│   ├── Admin review queue
│   └── Auto-flag for prohibited keywords
│
└── Data Protection
    ├── HTTPS everywhere
    ├── CORS policy
    ├── Input validation + parameterized queries (SQL injection prevention)
    └── GDPR-ready: data export + account deletion
```

---

## Progress & Rewards (XP System)

### How Users Earn XP

| Action | XP Reward |
|---|---|
| Complete a Foundation lesson | 500 XP |
| Complete an Applied lesson | 800 XP |
| Complete an Advanced lesson | 1200 XP |
| Win a moral scenario | 50–250 XP |
| Daily check-in streak | 20 XP/day |
| Peer mentoring session | 100 XP |
| Community reflection post (liked 10+) | 50 XP |

> All XP multiplied by MAS multiplier (1x–2x based on Moral Alignment Score)

### XP Levels

| Level | XP Required | Title |
|---|---|---|
| 1 | 0 | Moral Seeker |
| 5 | 5,000 | Moral Learner |
| 10 | 15,000 | Moral Builder |
| 15 | 35,000 | Moral Leader |
| 20 | 70,000 | Moral Pillar |

---

## Key Data Flows

### Flow 1 — Course Completion → Certificate
```
User opens lesson
    → Time-lock starts server-side timer
    → User reads content (min time enforced)
    → Randomized quiz served (50+ question pool)
    → User answers quiz (≥75% to pass)
    → Server validates answers
    → XP × MAS multiplier awarded
    → Digital certificate generated + stored
    → Badge added to profile
```

### Flow 2 — Moral Scenario → MAS + XP
```
Engine serves ethical dilemma
    → User selects choice (A / B / C)
    → Decision Engine calculates MAS delta
    → Consistency Tracker checks prior choices
    → MAS score updated (0–100)
    → XP multiplier recalculated (1x–2x)
    → XP reward granted
```

### Flow 3 — Educator Content Submission
```
Educator writes new course content
    → Submits via Educator Portal
    → Enters admin review queue
    → Admin approves / requests revisions
    → Approved course added to Learn page
    → Educator credited in course byline
```

### Flow 4 — B2B Credential Verification
```
Institution accesses B2B API (API key auth)
    → Submits user ID or certificate ID
    → API returns credential report:
        · Courses completed + scores
        · Moral Alignment Score history
        · Completion timestamps
    → Certificate ID verifiable via public endpoint
```

---

## Full Tech Stack

| Category | Technology |
|---|---|
| Frontend | React + Vite, plain CSS |
| Backend | Node.js + Express |
| Database | PostgreSQL |
| Cache | Redis |
| Auth | JWT + bcrypt |
| File Storage | S3-compatible object storage |
| Certificates | Server-generated signed PDFs |
| i18n | Custom i18n (EN / PAT / ES) |
| Hosting | Vercel (frontend) + Railway / Render (backend) |

---

## What's Built vs. Planned

| Feature | Status |
|---|---|
| Dashboard, Learn, Community, Network, Profile pages | ✅ Built |
| 20 Moral Pillar lesson structure | ✅ Built |
| Community feed + pillar tags | ✅ Built |
| Language switcher (US / JM / ES) | ✅ Built |
| Progress tracking (localStorage) | ✅ Built |
| Email auth + backend API | 🔜 Next |
| Server-side quiz validation + anti-cheat | 🔜 Next |
| XP system + MAS score | 🔜 Next |
| Digital certificates | 🔜 Next |
| Moral scenario engine | 🔜 Planned |
| Educator portal | 🔜 Planned |
| B2B employer verification API | 🔜 Planned |

---

*MVFN Architecture v2.0 — "Moral is the Leader"*
