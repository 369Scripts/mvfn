# Product Requirements Document
## MVFN — Moral Value Foundation Network

> *"Moral is the Leader"* — Fayah J.A. Henry

**Version:** 2.0
**Date:** 2026-06-11
**Author:** Fayah J.A. Henry
**Status:** Active
**Document Type:** Platform PRD

---

## Change Log

| Version | Date       | Author           | Changes                                          |
| ------- | ---------- | ---------------- | ------------------------------------------------ |
| 1.0     | 2026-05-25 | Fayah J.A. Henry | Initial PRD — App to dApp transformation (void)  |
| 2.0     | 2026-06-11 | Fayah J.A. Henry | Full rewrite — standard web platform, no crypto  |

---

## Table of Contents

1. [Product Overview](#1-product-overview)
2. [Goals and Background Context](#2-goals-and-background-context)
3. [Target Users](#3-target-users)
4. [Functional Requirements](#4-functional-requirements)
5. [Non-Functional Requirements](#5-non-functional-requirements)
6. [User Stories — Epics](#6-user-stories--epics)
7. [Technical Architecture Notes](#7-technical-architecture-notes)
8. [Development Phases](#8-development-phases)
9. [XP & Achievement Economy](#9-xp--achievement-economy)
10. [ScriptLabs Integration](#10-scriptlabs-integration)
11. [Success Metrics](#11-success-metrics)
12. [Open Questions](#12-open-questions)
13. [Appendix — Glossary](#13-appendix--glossary)

---

## 1. Product Overview

**MVFN (Moral Value Foundation Network)** is a moral education platform rooted in the philosophy of Fayah J.A. Henry's "Moral Guidelines for Young Minds." The platform teaches the 20 MVFN Moral Pillars through structured lessons, ethical scenario gameplay, and community reflection — rewarding learners with XP and digital certificates for verifiable moral growth.

### What Exists Today

The current MVFN is a React/Vite single-page application:

- 20 Moral Pillar lesson modules with content, quizzes, and reflections
- Progress tracking persisted to `localStorage`
- Social community feed with pillar tagging
- Profile page with achievements and progress list
- Interactive SVG network map of all 20 pillars
- Email signup / login with session persistence
- Language switcher: English (US), Patois (JM), Spanish (ES)
- Sidebar (desktop) + bottom nav (mobile) layout

### What We Are Building

We are extending the platform with a full backend, real authentication, and richer learning features:

1. **Backend API** (Node.js + Express) with real user accounts and session management
2. **Database persistence** (PostgreSQL) replacing localStorage
3. **Moral Scenario Engine** — ethical dilemma gameplay with Moral Alignment Score (MAS)
4. **Digital certificate issuance** for verified course completion
5. **Educator Portal** — community-submitted courses with admin review
6. **B2B credential verification API** — for employers and institutions
7. **Admin dashboard** — content moderation, course approvals, user management
8. **ScriptLabs staking integration** — when ScriptLabs' staking system is ready, MVFN will integrate it via API (see Section 10)

---

## 2. Goals and Background Context

### Mission

The MVFN is not just a product — it is a movement. The mission is to make moral education **rewarding, verifiable, and accessible**. Young people and communities should be able to build, track, and prove their moral growth.

### Why This Platform

| Problem                             | Status Quo                  | MVFN Solution                                      |
| ----------------------------------- | --------------------------- | -------------------------------------------------- |
| Moral growth is unmeasurable        | Self-reported                | MAS score tracked consistently across sessions     |
| Credentials can be faked            | Paper certificates           | Server-signed digital certificates with public verify endpoint |
| Education platforms extract value   | Users learn; platform profits | XP rewards + community recognition                |
| Quiz answers can be leaked          | Server stores raw answers    | Server-side validation only; answers not exposed   |
| Content can be manipulated          | Unversioned CMS              | Admin-controlled, versioned lesson content         |
| Moral education has no community    | Isolated learning            | Community feed, mentorship, pillar-tagged posts    |

### Strategic Goals

1. **Establish MVFN as the leading moral education credential** — recognized by employers, schools, and institutions.
2. **Build community ownership** — educator submissions and admin governance ensure the platform evolves with its users.
3. **Generate sustainable revenue** — B2B employer verification API and premium content tiers.
4. **Scale globally** — multi-language support (US/JM/ES), mobile-first design.
5. **Integrate staking** — when ScriptLabs' system is ready, reward learners who also participate in staking.

---

## 3. Target Users

### Primary: The Learner

**Who:** Anyone (14–100) seeking personal moral development, students, and people drawn to ethical self-improvement.
**Motivation:** Learn the MVFN moral framework, earn verifiable certificates, build moral alignment, earn XP.
**Pain Points:** No way to track or prove character growth; education systems don't reward ethics.

### Secondary: The Educator

**Who:** Teachers, community leaders, moral coaches, and MVFN community members who want to contribute content.
**Motivation:** Share knowledge, build reputation, contribute to the movement.
**Pain Points:** No structured way to contribute educational IP to a platform with real reach.

### Tertiary: The Employer / Institution

**Who:** HR managers, schools, apprenticeship programs, and community organizations verifying candidate character.
**Motivation:** Hire or admit candidates with proven moral reasoning, not just academic credentials.
**Pain Points:** No objective, verifiable way to assess character; references are subjective.

### Quaternary: The Admin / MVFN Team

**Who:** Fayah J.A. Henry and the MVFN team managing content, moderation, and platform direction.
**Motivation:** Maintain content quality, approve educator submissions, grow the community.

---

## 4. Functional Requirements

### FR-1: Authentication & Accounts

| ID     | Requirement                                                              | Priority |
| ------ | ------------------------------------------------------------------------ | -------- |
| FR-1.1 | User can sign up with name, email, and password                          | MUST     |
| FR-1.2 | Email format and password strength validated before account creation     | MUST     |
| FR-1.3 | User can log in with email and password                                  | MUST     |
| FR-1.4 | Sessions persist via JWT; user stays logged in across page refreshes     | MUST     |
| FR-1.5 | User can log out from sidebar or profile page                            | MUST     |
| FR-1.6 | Password reset via email link                                            | SHOULD   |
| FR-1.7 | Profile handle auto-generated from name; user can edit it                | SHOULD   |

### FR-2: Learning Engine

| ID     | Requirement                                                                  | Priority |
| ------ | ---------------------------------------------------------------------------- | -------- |
| FR-2.1 | All 20 Moral Pillar lesson modules accessible to logged-in users             | MUST     |
| FR-2.2 | Each lesson contains: content sections, knowledge check quiz, and reflection | MUST     |
| FR-2.3 | Quiz requires ≥ 75% correct to mark lesson complete                          | MUST     |
| FR-2.4 | Server validates quiz answers — client never determines pass/fail            | MUST     |
| FR-2.5 | Minimum session time enforced before quiz unlocks (anti-cheat)               | SHOULD   |
| FR-2.6 | Question pool randomized per user per attempt (50+ questions/lesson)         | SHOULD   |
| FR-2.7 | Lesson completion recorded to database and synced across devices             | MUST     |
| FR-2.8 | XP awarded on verified lesson completion                                     | MUST     |
| FR-2.9 | Digital certificate issued on lesson completion; downloadable PDF            | SHOULD   |

### FR-3: XP & Achievement System

| ID     | Requirement                                                            | Priority |
| ------ | ---------------------------------------------------------------------- | -------- |
| FR-3.1 | XP balance tracked per user; visible on Dashboard and Profile          | MUST     |
| FR-3.2 | XP rewards issued for: lessons, scenarios, daily check-in, mentoring   | MUST     |
| FR-3.3 | MAS multiplier (1x–2x) applied to XP based on Moral Alignment Score    | MUST     |
| FR-3.4 | XP level system (Seeker → Learner → Builder → Leader → Pillar)         | MUST     |
| FR-3.5 | Achievement badges unlocked at milestone thresholds                    | MUST     |
| FR-3.6 | XP and level history viewable on Profile                               | SHOULD   |

### FR-4: Moral Alignment Score (MAS) & Scenario Engine

| ID     | Requirement                                                                       | Priority |
| ------ | --------------------------------------------------------------------------------- | -------- |
| FR-4.1 | Moral Dilemma Player serves ethical scenarios tagged by pillar and difficulty     | MUST     |
| FR-4.2 | Each choice maps to a MAS delta; MAS range 0–100                                  | MUST     |
| FR-4.3 | MAS multiplier applied to all XP: 0–33 = 1.0x, 34–66 = 1.5x, 67–100 = 2.0x      | MUST     |
| FR-4.4 | MAS history graph visible on Profile                                              | SHOULD   |
| FR-4.5 | Leaderboard: MAS rankings by pillar, weekly + all-time                            | SHOULD   |
| FR-4.6 | Daily check-in grants base XP; streak bonus up to 30 days                        | MUST     |
| FR-4.7 | Consistency Tracker rewards coherent moral reasoning across sessions              | SHOULD   |

### FR-5: Community

| ID     | Requirement                                                               | Priority |
| ------ | ------------------------------------------------------------------------- | -------- |
| FR-5.1 | Community feed: users post moral reflections tagged by pillar             | MUST     |
| FR-5.2 | Posts can be liked and commented on                                       | MUST     |
| FR-5.3 | Filter feed by moral pillar                                               | MUST     |
| FR-5.4 | Reported content reviewed in admin moderation queue                      | MUST     |
| FR-5.5 | Posts stored in database (not just browser state)                         | MUST     |

### FR-6: Educator Portal

| ID     | Requirement                                                                    | Priority |
| ------ | ------------------------------------------------------------------------------ | -------- |
| FR-6.1 | Educators can submit new courses via a submission form                         | MUST     |
| FR-6.2 | Submitted course enters admin review queue (no fee required initially)         | MUST     |
| FR-6.3 | Admin approves, requests revisions, or rejects submitted course               | MUST     |
| FR-6.4 | Approved courses published to the Learn page with educator byline             | MUST     |
| FR-6.5 | Educator earns XP recognition for each student completing their course        | SHOULD   |

### FR-7: B2B Credential Verification API

| ID     | Requirement                                                               | Priority |
| ------ | ------------------------------------------------------------------------- | -------- |
| FR-7.1 | Institutions register for API access (API key issued)                    | MUST     |
| FR-7.2 | API input: user ID or certificate ID                                     | MUST     |
| FR-7.3 | API output: courses completed, scores, MAS history, completion dates     | MUST     |
| FR-7.4 | Public certificate verify endpoint (no API key required, by cert ID)     | MUST     |
| FR-7.5 | Rate limited per API key                                                 | MUST     |

### FR-8: ScriptLabs Staking Integration (Future)

| ID     | Requirement                                                                        | Priority |
| ------ | ---------------------------------------------------------------------------------- | -------- |
| FR-8.1 | MVFN backend connects to ScriptLabs staking system via authenticated API           | MUST     |
| FR-8.2 | MVFN learners who also stake through ScriptLabs receive bonus XP multiplier        | MUST     |
| FR-8.3 | Staking status displayed on MVFN Profile (verified via ScriptLabs API)             | SHOULD   |
| FR-8.4 | MVFN does not handle any funds — all staking transactions remain on ScriptLabs     | MUST     |
| FR-8.5 | Integration activates only after ScriptLabs staking system is live and audited     | MUST     |

---

## 5. Non-Functional Requirements

### NFR-1: Performance

| ID      | Requirement                       | Target                        |
| ------- | --------------------------------- | ----------------------------- |
| NFR-1.1 | Page load time (frontend)         | < 3 seconds on 4G             |
| NFR-1.2 | API response time                 | < 500ms (p95)                 |
| NFR-1.3 | Leaderboard refresh interval      | Every 5 minutes (Redis cache) |

### NFR-2: Security

| ID      | Requirement                                                               |
| ------- | ------------------------------------------------------------------------- |
| NFR-2.1 | Passwords hashed with bcrypt (min cost factor 12)                         |
| NFR-2.2 | JWT tokens expire after 24 hours; refresh token rotation                  |
| NFR-2.3 | Quiz answers validated server-side only; never trusted from client        |
| NFR-2.4 | All API endpoints rate-limited; brute-force protection on login           |
| NFR-2.5 | B2B API keys rotated every 90 days; all requests HTTPS only               |
| NFR-2.6 | SQL injection prevention via parameterized queries                        |
| NFR-2.7 | CORS policy restricts API access to authorized origins                    |

### NFR-3: Scalability

| ID      | Requirement                                              |
| ------- | -------------------------------------------------------- |
| NFR-3.1 | Architecture supports 100,000+ registered users          |
| NFR-3.2 | PostgreSQL designed for sharding at 1M+ users            |
| NFR-3.3 | Redis cache reduces database load for leaderboards       |

### NFR-4: Accessibility & Internationalization

| ID      | Requirement                                                               |
| ------- | ------------------------------------------------------------------------- |
| NFR-4.1 | All i18n routes preserved: US English, Jamaican Patois, Spanish           |
| NFR-4.2 | Mobile-first responsive design across all pages                           |
| NFR-4.3 | WCAG 2.1 AA accessibility compliance                                      |

---

## 6. User Stories — Epics

### Epic 1: Account & Auth

**As a learner,** I want to create an account and stay logged in so my progress is always saved and accessible from any device.

| Story                       | Acceptance Criteria                                                             |
| --------------------------- | ------------------------------------------------------------------------------- |
| Sign up with email          | Form validates name, email format, 6-char password, confirm match. Account created. |
| Log in                      | Email + password authenticates. JWT stored. Redirects to Dashboard.             |
| Stay logged in on refresh   | JWT persists session. Guest/stale sessions are cleared automatically.           |
| Reset password              | Email link triggers reset flow. New password saved. Old token invalidated.       |

---

### Epic 2: Earn on Course Completion

**As a learner,** I want to complete a moral lesson and receive an XP reward and digital certificate, so my learning is tracked and recognized.

| Story                       | Acceptance Criteria                                                             |
| --------------------------- | ------------------------------------------------------------------------------- |
| Complete lesson + quiz      | Pass quiz (≥75%). Server validates. XP awarded × MAS multiplier.               |
| Receive digital certificate | PDF certificate generated with name, lesson title, date. Downloadable from profile. |
| Progress saved to database  | Completion persists after logout. Shows correctly on new device.                |

---

### Epic 3: Moral Scenario Gameplay

**As a learner,** I want to play through ethical dilemmas and see my Moral Alignment Score evolve, so I understand my moral reasoning and earn higher XP multipliers.

| Story                       | Acceptance Criteria                                                             |
| --------------------------- | ------------------------------------------------------------------------------- |
| Scenario served by pillar   | Dilemma displayed with A/B/C choices. Tagged by pillar and difficulty.          |
| MAS updates after choice    | MAS meter animates to new score. Delta (+/-) shown.                             |
| Multiplier preview shown    | Dashboard and scenario screen show current XP multiplier (1x / 1.5x / 2x).     |
| Daily check-in              | Button available once per day. Streak counter increments. XP deposited.         |

---

### Epic 4: Community & Educator

**As a community member,** I want to share reflections, follow others, and contribute courses so the MVFN community grows and teaches itself.

| Story                           | Acceptance Criteria                                                         |
| ------------------------------- | --------------------------------------------------------------------------- |
| Post reflection to feed         | Text posted with pillar tag. Appears in community feed immediately.         |
| Like and comment on posts       | Like count increments. Comments thread below post.                          |
| Submit course as educator       | Submission form sends course for admin review. Status tracked in profile.   |
| Admin approves and publishes    | Approved course appears on Learn page with educator byline.                 |

---

### Epic 5: Employer Credential Verification

**As an employer,** I want to verify a candidate's moral credentials so I can trust the authenticity of their character record.

| Story                         | Acceptance Criteria                                                           |
| ----------------------------- | ----------------------------------------------------------------------------- |
| Register for B2B API          | Registration flow issues API key. Access documented at /api/docs.             |
| Submit ID for verification    | API returns JSON with courses, scores, dates within 500ms.                    |
| Verify single certificate     | Public endpoint verifies cert ID. Returns valid/invalid + course details.     |

---

### Epic 6: ScriptLabs Staking Integration

**As a learner who stakes through ScriptLabs,** I want my staking status to be recognized on MVFN so I receive a bonus XP multiplier for my commitment to the ecosystem.

| Story                           | Acceptance Criteria                                                           |
| ------------------------------- | ----------------------------------------------------------------------------- |
| MVFN reads staking status       | MVFN API queries ScriptLabs API with user's linked identifier.                |
| Bonus multiplier applied        | Staking users see +0.5x XP bonus on top of MAS multiplier.                   |
| Staking badge on profile        | Profile shows "ScriptLabs Staker" badge when verified as active.              |
| No funds handled by MVFN        | All stake/unstake actions redirect to ScriptLabs. MVFN only reads status.     |

---

## 7. Technical Architecture Notes

> Full architecture detail lives in [../mvfn_architecture.md](../mvfn_architecture.md).

### Frontend
- React + Vite, plain CSS, no routing library (state-based navigation)
- Inter font, tri-color (green/gold/red) design system
- i18n: US English, Jamaican Patois, Spanish

### Backend
- Node.js + Express REST API
- JWT authentication + bcrypt password hashing
- PostgreSQL — users, progress, posts, certificates, educator queue
- Redis — session cache, leaderboard refresh, rate limiting
- S3-compatible object storage — certificate PDFs, media assets

### Certificates
- Server-generated, cryptographically signed PDFs
- Public verify endpoint: `GET /api/verify/:certificateId`

### ScriptLabs Integration (future)
- MVFN backend polls ScriptLabs REST API for staking status
- Webhook from ScriptLabs notifies MVFN when staking status changes
- Integration spec defined in `docs/scriptlabs-mvfn-agreement.md`

---

## 8. Development Phases

### Phase 1 — Backend Foundation (Weeks 1–4)
**Goal:** Replace localStorage with a real backend. All existing features persist to database.

| Task                              | Details                                               |
| --------------------------------- | ----------------------------------------------------- |
| Node.js + Express API setup        | Project scaffold, middleware, error handling          |
| PostgreSQL schema                  | Users, lessons, progress, posts, certificates         |
| JWT auth endpoints                 | POST /auth/signup, /auth/login, /auth/logout          |
| Migrate lesson progress to DB      | Frontend reads progress from API instead of localStorage |
| Community posts to DB              | Posts/likes/comments persisted server-side            |

**Exit Criteria:** Sign up, log in, complete a lesson, post to community — all persisted in PostgreSQL.

---

### Phase 2 — Learning Engine (Weeks 5–8)
**Goal:** Server-side quiz validation, XP system, digital certificates.

| Task                              | Details                                               |
| --------------------------------- | ----------------------------------------------------- |
| Server-side quiz validation        | Answer checking moved to API; client only submits     |
| Question pool + randomization      | 50+ questions per lesson; randomized per user/attempt |
| Time-lock service                  | Server enforces min session time before quiz unlocks  |
| XP system + MAS multiplier         | XP awarded on completion; multiplier applied          |
| Certificate generation             | Signed PDF on lesson pass; stored in S3              |
| Public verify endpoint             | GET /api/verify/:id returns cert details or 404       |

**Exit Criteria:** Quiz validated server-side. Certificate downloadable from profile.

---

### Phase 3 — Scenarios & MAS (Weeks 9–12)
**Goal:** Moral scenario gameplay and alignment scoring.

| Task                              | Details                                               |
| --------------------------------- | ----------------------------------------------------- |
| Scenario library (300+ dilemmas)  | Authored by Fayah; stored in PostgreSQL               |
| Moral Dilemma Player UI           | Card-based display, A/B/C choices                     |
| Decision Engine + MAS Calculator  | Delta per choice; weighted scoring; 0–100 range       |
| Consistency Tracker               | Cross-session coherence bonus                         |
| Daily check-in system             | Once-per-day XP; streak counter                       |
| Leaderboard                       | MAS rankings by pillar; Redis-cached                  |

**Exit Criteria:** Playing scenarios updates MAS. Multiplier visibly affects XP rewards.

---

### Phase 4 — Educator Portal & Admin (Weeks 13–16)
**Goal:** Community course contributions and admin governance.

| Task                              | Details                                               |
| --------------------------------- | ----------------------------------------------------- |
| Educator submission form           | Title, pillar, content, questions submitted to API    |
| Admin review dashboard             | List pending submissions; approve / revise / reject   |
| Approved course published          | Appears on Learn page with educator byline            |
| Content moderation queue           | Flagged community posts reviewed by admin             |

**Exit Criteria:** Educator can submit a course. Admin can approve it. It appears in Learn.

---

### Phase 5 — B2B API & ScriptLabs Integration (Weeks 17–20)
**Goal:** Employer verification API and ScriptLabs staking hookup.

| Task                              | Details                                               |
| --------------------------------- | ----------------------------------------------------- |
| B2B API endpoints                  | API key auth; credential report; rate limiting        |
| API documentation                  | OpenAPI spec at /api/docs                             |
| ScriptLabs integration (API)       | Read staking status; apply XP bonus; profile badge    |
| Integration testing with ScriptLabs | Joint testing with ScriptLabs team before launch     |

**Exit Criteria:** B2B API returns valid reports. Stakers get correct XP bonus.

---

### Phase 6 — Hardening & Launch (Weeks 21–24)
**Goal:** Security audit, accessibility review, production deployment.

| Task                              | Details                                               |
| --------------------------------- | ----------------------------------------------------- |
| Security audit                     | Penetration test; OWASP top 10 review                 |
| Accessibility audit                | WCAG 2.1 AA compliance check                          |
| Performance testing                | Load test to 100k concurrent users                    |
| Production deployment              | Vercel (frontend), Railway/Render (backend)           |
| Monitoring setup                   | Uptime monitoring, error alerting, analytics          |

**Exit Criteria:** Security audit passed. Platform live in production.

---

## 9. XP & Achievement Economy

### XP Earn Table

| Action                                | Base XP    | Notes                                |
| ------------------------------------- | ---------- | ------------------------------------ |
| Complete a Foundation lesson          | 500 XP     | × MAS multiplier                     |
| Complete an Applied lesson            | 800 XP     | × MAS multiplier                     |
| Complete an Advanced lesson           | 1,200 XP   | × MAS multiplier                     |
| Win a moral scenario                  | 50–250 XP  | Scales by difficulty × MAS           |
| Daily check-in                        | 20 XP/day  | Streak bonus: +10/day, cap 30 days   |
| Peer mentoring session                | 100 XP     | Per verified session                 |
| Community reflection post (10+ likes) | 50 XP      | Once per post                        |
| ScriptLabs staker bonus               | +0.5x      | Applied to all XP while staking      |

### XP Level Table

| Level | XP Required | Title          |
| ----- | ----------- | -------------- |
| 1     | 0           | Moral Seeker   |
| 5     | 5,000       | Moral Learner  |
| 10    | 15,000      | Moral Builder  |
| 15    | 35,000      | Moral Leader   |
| 20    | 70,000      | Moral Pillar   |

### MAS Multiplier Table

| MAS Range | XP Multiplier |
| --------- | ------------- |
| 0 – 33    | 1.0×          |
| 34 – 66   | 1.5×          |
| 67 – 100  | 2.0×          |

---

## 10. ScriptLabs Integration

The staking economy for MVFN is being developed separately by ScriptLabs. MVFN will integrate with ScriptLabs via API once their staking system is live. **MVFN never handles funds** — all staking actions occur on ScriptLabs' platform.

For full contractual and integration terms, see:
**[docs/scriptlabs-mvfn-agreement.md](./scriptlabs-mvfn-agreement.md)**

---

## 11. Success Metrics

### Launch Targets (6 months post-launch)

| Metric                        | Target        |
| ----------------------------- | ------------- |
| Registered users              | 10,000        |
| Lessons completed             | 25,000        |
| Certificates issued           | 5,000         |
| Daily active learners         | 1,000+        |
| Community posts               | 10,000+       |
| Educator courses submitted    | 25+           |
| Educator courses approved     | 15+           |
| B2B API customers             | 5+            |
| Average MAS score (platform)  | ≥ 55          |

### Health Indicators

| Signal                         | Healthy               | Warning     |
| ------------------------------ | --------------------- | ----------- |
| Quiz server validation rate    | > 99%                 | < 97%       |
| Lesson completion rate         | > 60% starts → finish | < 40%       |
| Community post report rate     | < 1% of posts flagged | > 3%        |
| API uptime                     | > 99.9%               | < 99.5%     |
| Certificate verify success     | > 99.5%               | < 98%       |

---

## 12. Open Questions

| #    | Question                                                                   | Owner              | Deadline        |
| ---- | -------------------------------------------------------------------------- | ------------------ | --------------- |
| OQ-1 | What hosting provider for backend? Railway vs. Render vs. self-hosted?    | Dev Lead           | Phase 1 kickoff |
| OQ-2 | Who authors the 300+ moral scenario library? Fayah only, or open call?    | Fayah              | Phase 3 kickoff |
| OQ-3 | What is the B2B API pricing model — monthly fee or per-query?             | Fayah              | Phase 5 kickoff |
| OQ-4 | Will localStorage progress from early users be migrated to the database?  | Dev Lead           | Phase 1 kickoff |
| OQ-5 | ScriptLabs API — what identifier links an MVFN user to a ScriptLabs user? | ScriptLabs + Fayah | Phase 5 kickoff |

---

## 13. Appendix — Glossary

| Term              | Definition                                                                                     |
| ----------------- | ---------------------------------------------------------------------------------------------- |
| **MAS**           | Moral Alignment Score — a 0–100 score tracking a learner's moral reasoning coherence          |
| **XP**            | Experience Points — the in-platform reward currency earned for learning and participation     |
| **Certificate**   | A server-signed PDF credential issued on verified course completion                           |
| **ScriptLabs**    | Technology development partner; also operates the external staking system that integrates with MVFN |
| **Moral Pillar**  | One of the 20 foundational moral values defined in the MVFN framework by Fayah J.A. Henry    |
| **Educator**      | A community member who submits original course content for admin review and publication       |
| **MAS Multiplier** | A coefficient (1x–2x) applied to XP rewards based on the learner's current MAS score        |
| **Staking Bonus** | An additional 0.5x XP multiplier granted to users who are actively staking via ScriptLabs    |
| **B2B API**       | A REST API that allows employers and institutions to verify a learner's credentials           |
| **Livity**        | Rastafari term for a way of living aligned with natural and moral principles; core to MVFN   |
| **Overstanding**  | MVFN/Rastafari term for deep comprehension; used in place of "understanding"                  |

---

*MVFN — "Moral is the Leader" — © Fayah J.A. Henry 2026*
*Developed in partnership with ScriptLabs*
