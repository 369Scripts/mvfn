# ScriptLabs – MVFN Partnership & Services Agreement

**Document Type:** Partnership and Technology Services Agreement  
**Parties:**  
- **ScriptLabs** — Technology development partner and staking system operator  
- **MVFN (Moral Value Foundation Network)** — Platform owner and content IP holder  

**Effective Date:** To be signed  
**Version:** 1.0 Draft

---

## 1. Parties and Purpose

**1.1 ScriptLabs** is engaged as the exclusive technology development partner and operator of the staking reward infrastructure for the MVFN platform.

**1.2 MVFN** retains full ownership of all educational content, moral curriculum, platform brand, user data, and intellectual property related to the Moral Value Foundation Network.

**1.3 Purpose:** This agreement defines the scope of ScriptLabs' development and operational services, the terms of staking system integration, IP boundaries, data responsibilities, and compensation arrangements between the two parties.

---

## 2. Scope of Services

### 2.1 Platform Development (ScriptLabs → MVFN)

ScriptLabs agrees to design, build, and maintain the following on behalf of MVFN:

| Service | Description |
|---|---|
| Backend API | Node.js + Express REST API serving all MVFN frontend data |
| Database Layer | PostgreSQL schema design, migrations, and maintenance |
| Auth Service | JWT issuance, refresh token rotation, bcrypt password hashing |
| Certificate Service | PDF certificate generation and public verification endpoint |
| Analytics Pipeline | MAS trends, course completion rates, engagement metrics |
| B2B API | Employer/institution credential verification endpoints |
| Infrastructure | Hosting setup, CI/CD pipeline, monitoring, and uptime SLA |

### 2.2 Staking System (ScriptLabs — Operated Independently)

ScriptLabs builds and operates a staking reward system as a **separate, independent platform**. MVFN integrates with this system via read-only API calls only.

Key boundaries:
- ScriptLabs' staking system is operated and controlled entirely by ScriptLabs
- MVFN **never** holds, transfers, or manages any user funds or staking assets
- MVFN's role is limited to displaying staking status data returned by ScriptLabs' API
- All financial liability related to the staking system remains solely with ScriptLabs

### 2.3 Staking API Integration

Once ScriptLabs' staking system is live, MVFN will integrate via a read-only API:

**MVFN reads from ScriptLabs API:**
- User staking status (active / inactive)
- Staking tier level
- Rewards accrued (display only)
- Unlock status for gated MVFN features

**MVFN never sends to ScriptLabs API:**
- Fund transfers or financial instructions
- Private user credentials
- Wallet private keys or signing requests

**API authentication:** ScriptLabs provides MVFN with a server-side API key. MVFN stores it as a backend environment variable, never exposed to the frontend.

---

## 3. Intellectual Property

### 3.1 MVFN Retains

- All 20 Moral Pillar lesson content and curriculum
- Moral Alignment Score (MAS) methodology
- MVFN brand, name, logo, and visual identity
- All community content and user-generated reflections
- Certificate designs and credential framework
- Platform domain, trademarks, and associated materials

### 3.2 ScriptLabs Retains

- Staking system architecture, smart contracts (if any), and operation
- Internal tooling and development infrastructure not specific to MVFN
- Reusable software components not exclusively built for MVFN

### 3.3 Jointly Commissioned Work

All backend code, API services, and infrastructure built specifically for MVFN under Section 2.1 shall be owned by MVFN upon full payment, with ScriptLabs retaining a non-exclusive license for portfolio and reference purposes.

---

## 4. Data Privacy and User Protection

**4.1** MVFN owns all user data collected through the MVFN platform.

**4.2** ScriptLabs shall not sell, share, or exploit MVFN user data for any purpose outside of providing contracted services.

**4.3** ScriptLabs shall implement industry-standard security practices on all MVFN infrastructure, including encrypted data at rest, HTTPS enforcement, and access-controlled production environments.

**4.4** In the event of a data breach affecting MVFN users, ScriptLabs shall notify MVFN within 48 hours of discovery.

**4.5** Both parties agree to comply with applicable data protection regulations (GDPR, CCPA, and equivalent) for users in their respective jurisdictions.

---

## 5. Compensation and Payment Terms

*(To be completed at time of signing)*

| Item | Amount / Terms |
|---|---|
| Platform development fee | TBD |
| Ongoing maintenance retainer | TBD / month |
| Staking API access fee | TBD (revenue share or flat fee) |
| Payment schedule | TBD |
| Payment method | TBD |

---

## 6. Confidentiality

Both parties agree to keep confidential all non-public technical, financial, and strategic information shared during the course of this engagement. This obligation survives termination of the agreement for a period of 3 years.

---

## 7. Term and Termination

**7.1 Term:** This agreement is effective from the signed date and continues for an initial period of 24 months, auto-renewing annually unless terminated.

**7.2 Termination for convenience:** Either party may terminate with 60 days written notice.

**7.3 Termination for cause:** Either party may terminate immediately upon material breach that is not remedied within 14 days of written notice.

**7.4 Upon termination:**
- ScriptLabs will provide MVFN with a full data export and code handover within 30 days
- All MVFN IP, user data, and platform assets are returned to MVFN
- ScriptLabs' API access to MVFN systems is revoked
- Outstanding payments become immediately due

---

## 8. Dispute Resolution

Disputes shall first be addressed through good-faith negotiation between designated representatives of each party. If unresolved within 30 days, disputes will be submitted to binding arbitration under the rules of [Arbitration Body TBD], with proceedings conducted in [Jurisdiction TBD].

---

## 9. Limitation of Liability

Each party's liability under this agreement is limited to the total fees paid or payable in the 12 months preceding the claim. Neither party is liable for indirect, consequential, or punitive damages.

ScriptLabs' staking system financial liabilities are explicitly excluded from any claim against MVFN, and MVFN's educational platform liabilities are excluded from any claim against ScriptLabs' staking operations.

---

## 10. Signatures

| Party | Representative | Title | Date | Signature |
|---|---|---|---|---|
| MVFN | Fayah J.A. Henry | Founder | | |
| ScriptLabs | [Name] | [Title] | | |

---

*This document is a working draft. Legal review by qualified counsel in the relevant jurisdiction(s) is required before execution.*
