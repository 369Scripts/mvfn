# Product Requirements Document
## MVFN — Moral Value Foundation Network
### App → dApp Transformation

> *"Moral is the Leader"* — Fayah J.A. Henry

**Version:** 1.0  
**Date:** 2026-05-25  
**Author:** Fayah J.A. Henry  
**Status:** Draft — Ready for Architect Review  
**Document Type:** BMAD-Method PRD  

---

## Change Log

| Version | Date       | Author           | Changes                                                                                     |
| ------- | ---------- | ---------------- | ------------------------------------------------------------------------------------------- |
| 1.0     | 2026-05-25 | Fayah J.A. Henry | Initial PRD — App to dApp transformation                                                    |
| 1.1     | 2026-05-26 | Fayah J.A. Henry | Added ERC-1155 (achievement badges + cosmetics); ERC-4337 Account Abstraction as UX layer  |

---

## Table of Contents

1. [Product Overview](#1-product-overview)
2. [Goals and Background Context](#2-goals-and-background-context)
3. [Target Users](#3-target-users)
4. [Functional Requirements](#4-functional-requirements)
5. [Non-Functional Requirements](#5-non-functional-requirements)
6. [User Stories — Epics](#6-user-stories--epics)
7. [Technical Architecture Notes](#7-technical-architecture-notes)
8. [App → dApp Transformation Plan](#8-app--dapp-transformation-plan)
9. [Token Economy Specification](#9-token-economy-specification)
10. [Out of Scope — v1.0](#10-out-of-scope--v10)
11. [Success Metrics](#11-success-metrics)
12. [Open Questions](#12-open-questions)
13. [Appendix — Glossary](#13-appendix--glossary)

---

## 1. Product Overview

**MVFN (Moral Value Foundation Network)** is a Web3 play-to-earn moral education platform rooted in the philosophy of Fayah J.A. Henry's "Moral Guidelines for Young Minds." The platform teaches the 20 MVFN Moral Pillars through structured lessons, ethical scenario gameplay, and community reflection — rewarding learners with **MRL tokens** and **soul-bound credentials** for verifiable moral growth.

### What Exists Today (the App)

The current MVFN is a React/Vite single-page application hosted at `fmckenzie05.github.io/MVFN`:

- 20 Moral Pillar lesson modules with content, quizzes, and reflections
- Progress tracking persisted to `localStorage`
- Social community feed with pillar tagging
- Profile page with achievements and progress list
- Interactive SVG network map of all 20 pillars
- Sidebar (desktop) + bottom nav (mobile) layout
- Language switcher: English (US), English (JM), Spanish

### What We Are Building (the dApp)

We are extending and transforming the existing app into a fully decentralized application by:

1. Adding **wallet-based identity** (wagmi + RainbowKit) while preserving Web2 login
2. Deploying the **MRL ERC-20 token** on Ethereum L2 (Base) with an on-chain reward economy
3. Issuing **soul-bound CourseNFTs** (ERC-5192) as tamper-proof, verifiable credentials
4. Minting **Achievement Badges and Cosmetic NFTs** (ERC-1155) in a single multi-token contract — semi-fungible badges for milestones, transferable cosmetics purchasable with MRL, all batch-mintable for gas efficiency
5. Deploying **ERC-4337 Account Abstraction** as a UX layer — enabling gasless transactions (Paymaster-sponsored), social-login smart wallets (no seed phrase), and batched UserOperations so non-crypto-native learners can onboard in seconds
6. Integrating **ZK-proof-based quiz verification** (Circom + snarkjs) so answers stay private
7. Building the **Moral Game Engine** with a Moral Alignment Score (MAS) reward multiplier
8. Launching **MVFN-Intellusia DAO** governance so the community owns course approvals and treasury
9. Opening a **B2B API** for employer credential verification
10. Migrating content to **IPFS/Filecoin** for censorship-resistant storage

---

## 2. Goals and Background Context

### Mission

The MVFN is not just a product — it is a movement. The mission is to make moral education **rewarding, verifiable, and self-sovereign**. Young people and communities should be able to prove moral growth without trusting a third party to validate it, buy it, or take it away.

### Why Blockchain / Why Now

| Problem                                | Web2 Status Quo               | MVFN dApp Solution                                  |
| -------------------------------------- | ----------------------------- | --------------------------------------------------- |
| Credentials can be faked or bought     | Certificates on paper / email | Soul-bound NFT — tied to wallet, non-transferable   |
| Moral growth is unmeasurable           | Self-reported                 | On-chain MAS history, consistent across sessions    |
| Education platforms extract value      | Users learn; platform profits | Users earn MRL tokens for genuine learning          |
| Quiz answers can be leaked or guessed  | Server stores answers         | ZK-proof — answers never leave the learner's device |
| 1 person can create many fake accounts | Email signup abuse            | Proof of Humanity — 1 wallet per verified person    |
| Content can be censored or removed     | Centralized server            | IPFS/Filecoin — content survives the platform                          |
| Crypto onboarding is too hard for most | Seed phrases, gas fees        | ERC-4337 smart wallets + Paymaster — email login, zero gas for learner |

### Strategic Goals

1. **Establish MVFN as the leading on-chain moral credential** — recognized by employers, schools, and institutions.
2. **Create a self-sustaining token economy** — MRL rewards funded by the protocol treasury with halving schedule.
3. **Build community ownership** — DAO governance ensures the platform evolves with its users.
4. **Generate sustainable revenue** — B2B employer verification API and cosmetic NFT market.
5. **Scale globally** — Multi-language support (US/JM/ES), low-fee L2 for accessibility.

---

## 3. Target Users

### Primary: The Learner

**Who:** All people (14–100) seeking personal moral development, students, and anyone drawn to ethical self-improvement.  
**Motivation:** Learn the MVFN moral framework, earn verifiable credentials, build moral alignment, earn MRL.  
**Pain Points:** No way to prove character growth; education systems don't reward ethics; credentials are easy to fake.

### Secondary: The Educator

**Who:** Teachers, community leaders, moral coaches, and MVFN community members who want to contribute content.  
**Motivation:** Share knowledge, earn royalties from course completions, build reputation on-chain.  
**Pain Points:** No infrastructure to monetize educational IP in a fair, transparent way.

### Tertiary: The Employer / Institution

**Who:** HR managers, schools, apprenticeship programs, community organizations verifying candidate character.  
**Motivation:** Hire or admit candidates with proven moral reasoning, not just academic credentials.  
**Pain Points:** No objective, tamper-proof way to verify character; references are subjective and manipulable.

### Quaternary: The DAO Voter / MRL Holder

**Who:** Long-term community members who hold MRL and care about platform direction.  
**Motivation:** Govern course quality, protect token economics, shape the movement's direction.  
**Pain Points:** Existing platforms give users no meaningful governance voice.

---

## 4. Functional Requirements

### FR-1: Wallet Integration

| ID     | Requirement                                                                               | Priority |
| ------ | ----------------------------------------------------------------------------------------- | -------- |
| FR-1.1 | User can connect a wallet (MetaMask, WalletConnect, Coinbase Wallet) via RainbowKit modal | MUST     |
| FR-1.2 | Wallet can be linked to an existing Web2 account via signed message                       | MUST     |
| FR-1.3 | ENS name displays in place of 0x address on profile if available                          | SHOULD   |
| FR-1.4 | Guest / Web2-only sessions remain fully functional without wallet                                                          | MUST   |
| FR-1.5 | One wallet can be linked to only one account (enforced server-side + Proof of Humanity)                                    | MUST   |
| FR-1.6 | ERC-4337 smart wallet auto-created on first sign-in via social login (email / Google) — no seed phrase required for new users | SHOULD |
| FR-1.7 | Paymaster (ERC-4337) sponsors gas fees for all learner transactions — NFT mints and MRL reward claims require zero ETH from learner | MUST   |
| FR-1.8 | Bundler batches CourseNFT mint + MRL reward claim into a single UserOperation to minimize friction at lesson completion    | SHOULD |
| FR-1.9 | ERC-4337 smart wallet supports social recovery — learner can restore wallet access via guardian wallets or email           | SHOULD |

### FR-2: MRL Token Economy

| ID     | Requirement                                                               | Priority |
| ------ | ------------------------------------------------------------------------- | -------- |
| FR-2.1 | MRL ERC-20 token deployed on Base (Ethereum L2)                           | MUST     |
| FR-2.2 | MRL balance visible on Dashboard and Profile                              | MUST     |
| FR-2.3 | MRL rewards auto-released to wallet on verified course completion         | MUST     |
| FR-2.4 | Daily check-in awards 2 MRL/day; streak bonus +0.1 MRL/day (cap: 30 days) | MUST     |
| FR-2.5 | Peer mentoring session awards 10 MRL to mentor                            | SHOULD   |
| FR-2.6 | Community reflection posts with 10+ likes award 5 MRL                     | SHOULD   |
| FR-2.7 | 10% of all MRL spent is burned (deflationary mechanism)                   | MUST     |
| FR-2.8 | Reward emission schedule with halving every 2 years                       | MUST     |
| FR-2.9 | MRL transaction history viewable in Profile                               | MUST     |

### FR-3: Soul-Bound CourseNFT Credentials

| ID     | Requirement                                                                          | Priority |
| ------ | ------------------------------------------------------------------------------------ | -------- |
| FR-3.1 | CourseNFT (ERC-5192) minted to learner wallet on verified lesson completion          | MUST     |
| FR-3.2 | NFT is permanently non-transferable and bound to wallet                              | MUST     |
| FR-3.3 | NFT metadata includes: course title, pillar tag, score, timestamp, wallet address    | MUST     |
| FR-3.4 | Badge collection displayed on Profile page                                           | MUST     |
| FR-3.5 | Public verification endpoint: any employer can verify a credential by wallet address | MUST     |
| FR-3.6 | NFT metadata stored on IPFS with on-chain hash reference                             | MUST     |

### FR-4: ZK-Proof Quiz System (Anti-Cheat)

| ID     | Requirement                                                                 | Priority |
| ------ | --------------------------------------------------------------------------- | -------- |
| FR-4.1 | Quiz questions randomized per wallet per attempt from a 50+ question pool   | MUST     |
| FR-4.2 | ZK-proof generated client-side (snarkjs) before answer submission           | MUST     |
| FR-4.3 | Quiz answers never sent to server or written to blockchain                  | MUST     |
| FR-4.4 | GameVault smart contract verifies ZK-proof on-chain before releasing reward | MUST     |
| FR-4.5 | Server-side time-lock enforces minimum session duration before quiz unlocks | MUST     |
| FR-4.6 | Passing threshold: ≥ 75% correct answers                                    | MUST     |
| FR-4.7 | Cooldown period enforced on-chain between repeated attempts on same lesson  | MUST     |

> **[ARCHITECTURE NOTE — FR-4]** ZK circuit design is TBD; this must be resolved in a Phase 3 architecture spike before implementation begins. Options: (a) commit-reveal with hash-based proof — simpler, not a full ZK-SNARK; (b) single universal circuit with answer commitments embedded at content load time — true ZK but requires trusted setup. The choice determines the verification key structure, trusted setup process, and GameVault verifier interface. **Architect decision required before Phase 3 kickoff — this is a blocking design choice.**

### FR-5: Moral Alignment Score (MAS) and Game Engine

| ID     | Requirement                                                                         | Priority |
| ------ | ----------------------------------------------------------------------------------- | -------- |
| FR-5.1 | Moral Dilemma Player serves ethical scenarios from a library of 300+ dilemmas       | MUST     |
| FR-5.2 | Each choice maps to a MAS delta value; MAS range 0–100                              | MUST     |
| FR-5.3 | MAS multiplier applied to all MRL rewards: 0–33 = 1.0x, 34–66 = 1.5x, 67–100 = 2.0x | MUST     |
| FR-5.4 | Consistency Tracker rewards coherent moral reasoning across sessions                | SHOULD   |
| FR-5.5 | MAS history graph visible on Profile                                                | SHOULD   |
| FR-5.6 | Leaderboard: MAS rankings by pillar, weekly + all-time                              | SHOULD   |
| FR-5.7 | Scenarios tagged by moral pillar and difficulty level                               | MUST     |

### FR-6: DAO Governance

| ID     | Requirement                                                              | Priority |
| ------ | ------------------------------------------------------------------------ | -------- |
| FR-6.1 | MVFN DAO contract (OpenZeppelin Governor) deployed on Base               | MUST     |
| FR-6.2 | MRL-weighted voting: more MRL held = more voting power                   | MUST     |
| FR-6.3 | 7-day proposal window per vote                                           | MUST     |
| FR-6.4 | Community can vote on: new courses, scenario packs, treasury allocations | MUST     |
| FR-6.5 | DAO Governance Panel accessible from Community page                      | MUST     |
| FR-6.6 | Quorum threshold configurable by DAO                                     | SHOULD   |

> **[ASSUMPTION — FR-6]** Founding governance: a 3-of-5 founding multisig holds temporary veto power over proposals until 1,000 unique wallets have cast at least one vote, at which point governance transfers fully to MRL-weighted voting. This assumption is required for the OpenZeppelin Governor contract design. **Final model to be confirmed by Phase 3 kickoff — see OQ-5.**

### FR-7: Educator Portal

| ID     | Requirement                                                                      | Priority |
| ------ | -------------------------------------------------------------------------------- | -------- |
| FR-7.1 | Educators can submit new course content via Educator Portal                      | MUST     |
| FR-7.2 | Course submission requires 150 MRL fee (burned or sent to treasury)              | MUST     |
| FR-7.3 | Submitted course posted as DAO proposal for community vote                       | MUST     |
| FR-7.4 | Approved educator earns 5% royalty on every student's MRL reward for that course | MUST     |
| FR-7.5 | Royalty auto-distributed on-chain via Royalty Distributor contract               | MUST     |

### FR-8: B2B Employer Verification API

| ID     | Requirement                                                               | Priority |
| ------ | ------------------------------------------------------------------------- | -------- |
| FR-8.1 | Companies authenticate and pay ETH to access the B2B API                  | MUST     |
| FR-8.2 | API input: candidate wallet address                                       | MUST     |
| FR-8.3 | API output: courses completed, scores, MAS history, completion timestamps | MUST     |
| FR-8.4 | All data sourced from immutable on-chain records (cannot be falsified)    | MUST     |
| FR-8.5 | API rate-limited per paying company account                               | MUST     |

### FR-9: Identity & Sybil Resistance

| ID     | Requirement                                                            | Priority |
| ------ | ---------------------------------------------------------------------- | -------- |
| FR-9.1 | Proof of Humanity integration: one wallet per verified real person     | MUST     |
| FR-9.2 | Gitcoin Passport score gates access to higher-tier MRL reward tiers    | SHOULD   |
| FR-9.3 | Behavioral analysis: answer-speed monitoring and bot pattern detection | MUST     |
| FR-9.4 | Wallet activity graph analysis to detect coordinated farming           | SHOULD   |

### FR-11: Achievement Badges & Cosmetic NFTs (ERC-1155)

| ID      | Requirement                                                                                                           | Priority |
| ------- | --------------------------------------------------------------------------------------------------------------------- | -------- |
| FR-11.1 | Achievement badges minted as ERC-1155 tokens for platform milestones (e.g., "Completed 5 Pillars", "MAS 67+")        | MUST     |
| FR-11.2 | Cosmetic NFTs (profile frames, pillar titles, avatar borders) issued as ERC-1155 — transferable, purchasable with MRL | MUST     |
| FR-11.3 | ERC-1155 batch mint reduces gas costs vs. individual ERC-721 mints — all badges from a single contract call           | MUST     |
| FR-11.4 | Badge and cosmetic collection displayed on Profile page alongside soul-bound CourseNFTs (ERC-5192)                    | MUST     |
| FR-11.5 | ERC-1155 metadata (name, image, pillar tag, rarity) stored on IPFS with on-chain CID reference                       | MUST     |

### FR-10: Decentralized Storage

| ID      | Requirement                                                                  | Priority |
| ------- | ---------------------------------------------------------------------------- | -------- |
| FR-10.1 | All 20 lesson contents (text, video refs, reflection prompts) stored on IPFS | MUST     |
| FR-10.2 | 300+ moral scenario library stored on IPFS                                   | MUST     |
| FR-10.3 | CourseNFT metadata JSONs stored on IPFS with Filecoin pinning                | MUST     |
| FR-10.4 | IPFS CIDs referenced on-chain for content authenticity                       | MUST     |

---

## 5. Non-Functional Requirements

### NFR-1: Performance

| ID      | Requirement                            | Target                        |
| ------- | -------------------------------------- | ----------------------------- |
| NFR-1.1 | Page load time (frontend)              | < 3 seconds on 4G             |
| NFR-1.2 | ZK-proof generation time in browser    | < 10 seconds                  |
| NFR-1.3 | On-chain transaction confirmation (L2) | < 5 seconds                   |
| NFR-1.4 | Leaderboard refresh interval           | Every 5 minutes (Redis cache) |
| NFR-1.5 | The Graph query response time          | < 500ms                       |

### NFR-2: Security

| ID      | Requirement                                                                        |
| ------- | ---------------------------------------------------------------------------------- |
| NFR-2.1 | All smart contracts audited by OpenZeppelin before mainnet deployment              |
| NFR-2.2 | Bug bounty program launched post-audit                                             |
| NFR-2.3 | ZK-proof circuits reviewed by a third-party ZK specialist                          |
| NFR-2.4 | No quiz answers ever written to logs, server state, or blockchain                  |
| NFR-2.5 | Rate limiting enforced per wallet at Redis layer and smart contract cooldown gates |
| NFR-2.6 | B2B API keys rotated every 90 days; all requests HTTPS only                        |

### NFR-3: Scalability

| ID      | Requirement                                                      |
| ------- | ---------------------------------------------------------------- |
| NFR-3.1 | Architecture supports 100,000+ concurrent learners               |
| NFR-3.2 | PostgreSQL designed for sharding if user base exceeds 1M         |
| NFR-3.3 | IPFS content addressed — no server bottleneck on lesson delivery |
| NFR-3.4 | Base L2 handles micro-reward transactions without congestion     |

### NFR-4: Accessibility & Internationalization

| ID      | Requirement                                                               |
| ------- | ------------------------------------------------------------------------- |
| NFR-4.1 | All existing i18n routes preserved: US English, Jamaican English, Spanish |
| NFR-4.2 | Mobile-first responsive design maintained through all new UI additions    |
| NFR-4.3 | Wallet-free guest mode preserved for users not yet in Web3                |
| NFR-4.4 | WCAG 2.1 AA accessibility compliance                                      |

### NFR-5: Decentralization & Censorship Resistance

| ID      | Requirement                                                            |
| ------- | ---------------------------------------------------------------------- |
| NFR-5.1 | Lesson content survives if the MVFN web server goes down (IPFS)        |
| NFR-5.2 | On-chain credentials verifiable independently of MVFN's infrastructure |
| NFR-5.3 | DAO can replace any team-controlled parameter through governance       |

---

## 6. User Stories — Epics

### Epic 1: Wallet Onboarding

**As a learner,** I want to connect my crypto wallet to MVFN so I can earn MRL tokens and receive soul-bound credentials for my moral growth.

**Stories:**

| Story                                | Acceptance Criteria                                                                                             |
| ------------------------------------ | --------------------------------------------------------------------------------------------------------------- |
| Connect wallet via RainbowKit modal  | Modal shows MetaMask, WalletConnect, Coinbase options. Successful connection shows wallet address / ENS in nav. |
| Link wallet to existing Web2 account | Sign message flow links wallet. Account shows both email and wallet identity.                                   |
| View MRL balance on Dashboard        | Dashboard shows live MRL balance pulled from Base chain.                                                        |
| Disconnect wallet safely             | User can disconnect without losing Web2 session or lesson progress.                                             |

---

### Epic 2: Earn on Course Completion

**As a learner,** I want to complete a moral lesson and automatically receive a soul-bound credential NFT and MRL tokens, so my learning is permanently recorded and rewarded.

**Stories:**

| Story                          | Acceptance Criteria                                                                        |
| ------------------------------ | ------------------------------------------------------------------------------------------ |
| Time-lock enforced before quiz | Quiz tab is disabled until minimum session time has elapsed. Timer visible to user.        |
| Randomized ZK-quiz served      | Each quiz attempt shows a different question set. No two wallets see the same order.       |
| ZK-proof generated client-side | On quiz submission, proof generates in browser. No answers leave the device.               |
| Proof submitted to GameVault   | Passing proof triggers on-chain verification. Failed proof shows clear error message.      |
| CourseNFT minted to wallet     | Non-transferable NFT appears in Profile badge collection after mint.                       |
| MRL reward released to wallet  | MRL awarded = base reward × MAS multiplier. Transaction appears in wallet and Profile log. |

---

### Epic 3: Moral Alignment Score Gameplay

**As a learner,** I want to play through ethical dilemmas and see my Moral Alignment Score evolve, so I understand my moral reasoning patterns and earn higher MRL multipliers.

**Stories:**

| Story                                      | Acceptance Criteria                                                                   |
| ------------------------------------------ | ------------------------------------------------------------------------------------- |
| Scenario served from pillar-tagged library | Dilemma displayed with clear choice options (A/B/C). Tagged by pillar and difficulty. |
| MAS updates after each choice              | MAS meter animates to new score after choice. Change (+/-) shown.                     |
| Consistency bonus applied                  | If choices align with prior decisions, consistency bonus applied and shown.           |
| Reward multiplier preview shown            | Dashboard and scenario screen both show current MRL multiplier (1x / 1.5x / 2x).      |
| Daily check-in claimed                     | Button available once per day. Streak counter increments. MRL deposited on-chain.     |

---

### Epic 4: DAO Governance

**As an MRL holder,** I want to vote on course proposals and platform decisions, so the MVFN community controls the curriculum and treasury, not a single authority.

**Stories:**

| Story                           | Acceptance Criteria                                                                              |
| ------------------------------- | ------------------------------------------------------------------------------------------------ |
| View open proposals             | Governance Panel lists all active proposals with description, yes/no counts, and time remaining. |
| Cast a vote                     | User spends 50 MRL to vote. Vote recorded on-chain. Transaction confirmed before UI updates.     |
| Submit educator course proposal | Educator pays 150 MRL, submits course. Proposal appears in DAO queue within 24 hours.            |
| Proposal passes quorum          | After 7 days with quorum met, course auto-approved and added to Learn page.                      |

---

### Epic 5: Educator Contribution & Royalties

**As an educator,** I want to submit a moral lesson to MVFN, have the community approve it, and earn royalties every time a learner completes it — so I'm compensated fairly for contributing to the movement.

**Stories:**

| Story                             | Acceptance Criteria                                                                                         |
| --------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| Submit course via Educator Portal | Form accepts: title, pillar tag, content (text/video), question pool (50+ questions). 150 MRL fee required. |
| Track proposal status             | Educator dashboard shows proposal status: pending / voting / approved / rejected.                           |
| Royalty auto-paid on completion   | Each time a student completes the educator's course, 5% of the MRL reward is auto-sent to educator wallet.  |
| Royalty history viewable          | Educator Profile shows cumulative royalties earned and a per-completion log.                                |

---

### Epic 6: Employer Credential Verification

**As an employer,** I want to verify a candidate's moral credentials and MAS history on-chain so I can trust the authenticity of their character record without relying on a third-party reference.

**Stories:**

| Story                                  | Acceptance Criteria                                                                            |
| -------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Company registers for B2B API          | Registration flow collects ETH payment. API key issued.                                        |
| Submit wallet address for verification | API endpoint accepts wallet address. Returns JSON report within 2 seconds.                     |
| Report includes all credential data    | Report contains: courses completed, scores, pillar tags, dates, MAS history.                   |
| Verify single NFT independently        | Public endpoint allows anyone to verify a specific CourseNFT by token ID. No API key required. |

---

### Epic 7: Decentralized Content & Identity

**As a learner,** I want to know that the MVFN course content and my credentials cannot be deleted, censored, or faked — so my moral education is mine permanently.

**Stories:**

| Story                                     | Acceptance Criteria                                                                                 |
| ----------------------------------------- | --------------------------------------------------------------------------------------------------- |
| Lesson content loaded from IPFS           | Lessons load from IPFS gateway. Content CID matches on-chain reference.                             |
| Proof of Humanity verified                | Users who complete PoH verification get a "Verified Human" badge on profile.                        |
| Sybil attempt blocked                     | Second wallet linked to same PoH identity is rejected with clear error message.                     |
| Gitcoin Passport gates higher reward tier | Users with Passport score below threshold see standard rewards; above threshold see tier 2 rewards. |

---

## 7. Technical Architecture Notes

> Full architecture detail lives in [mvfn_architecture.md](../mvfn_architecture.md). This section summarizes constraints and decisions binding to the PRD.

### Blockchain Network

- **Primary chain:** Base (Ethereum L2) — chosen for low gas fees enabling micro-reward payouts
- **Fallback option:** Optimism — same OP Stack, near-identical developer experience
- **Testnet:** Base Sepolia — all contracts deployed and audited here before mainnet

### Smart Contract Stack

| Contract                    | Standard              | Purpose                                                                                    |
| --------------------------- | --------------------- | ------------------------------------------------------------------------------------------ |
| MoralToken (MRL)            | ERC-20                | Governance + reward token, deflationary supply                                             |
| CourseNFT                   | ERC-5192              | Soul-bound (non-transferable) completion credential                                        |
| GameVault                   | Custom + ZK Verifier  | Holds reward pool, validates ZK-proofs, enforces cooldowns                                 |
| MVFN DAO                    | OpenZeppelin Governor | MRL-weighted governance, course approvals, treasury                                        |
| BadgeAndCosmeticNFT         | ERC-1155              | Semi-fungible achievement badges + transferable cosmetics; batch-mintable in one contract  |
| SmartWalletFactory/Paymaster | ERC-4337             | Account Abstraction — smart wallet creation, sponsored gas (Paymaster), Bundler integration |

### ZK-Proof System

- **Circuit language:** Circom
- **Proof system:** Groth16 (via snarkjs)
- **Execution:** Client-side in browser — no server round-trip for answers
- **Constraint:** Circuit size must allow proof generation in < 10 seconds on mid-range mobile device

### Indexing & Query

- **The Graph subgraph** indexes: NFT mints, reward claims, DAO proposals and votes
- **Frontend queries** the subgraph — not the raw RPC — for all historical on-chain data

### Off-Chain Services

- **Node.js + Express + GraphQL** API for non-blockchain data (profiles, community posts, analytics)
- **PostgreSQL** for user profiles, MAS history, community posts, educator submissions
- **Redis** for session data, leaderboard cache (5-min refresh), wallet-level rate limiting

### Wallet Layer

- **wagmi v2** for React hooks over on-chain interactions
- **RainbowKit** for wallet connect UI (MetaMask, WalletConnect v2, Coinbase Wallet)
- **ethers.js / viem** for contract calls
- **ERC-4337 Account Abstraction (UX layer):**
  - **SmartWalletFactory** — deploys a smart contract wallet for each user on first interaction
  - **Paymaster** — sponsors gas for all learner transactions; funded from protocol treasury
  - **Bundler** (StackUp or Alchemy Bundler) — aggregates UserOperations and submits to the EntryPoint contract
  - **Social login bridge** (e.g., Web3Auth or Privy) — maps email/Google login to a deterministic ERC-4337 smart wallet; no seed phrase exposed to learner

---

## 8. App → dApp Transformation Plan

The transformation is organized into **7 sequential phases**. Each phase delivers independently usable value. No phase breaks existing functionality.

---

### Phase 1 — Web3 Foundation (Weeks 1–3)
**Goal:** Wire up wallet connection without breaking any existing features.

| Task                              | Details                                                                  |
| --------------------------------- | ------------------------------------------------------------------------ |
| Install wagmi + RainbowKit + viem            | Add to existing React/Vite project                                                              |
| Build Wallet Connect Modal                   | MetaMask, WalletConnect, Coinbase options                                                       |
| Add Web3 auth flow                           | Sign-message links wallet to Web2 account; server validates signature                           |
| ENS display                                  | Resolve ENS name and show on profile/nav if available                                           |
| MRL Balance Widget                           | Dashboard widget reads balance from chain (shows 0 until token deployed)                        |
| Preserve guest mode                          | All existing features work without wallet — no forced onboarding                                |
| ERC-4337 SmartWalletFactory + social login   | Deploy factory; integrate Web3Auth/Privy so email users get a smart wallet with no seed phrase  |
| Paymaster deployment (testnet)               | Deploy Paymaster on Base Sepolia; fund from test treasury; verify gas sponsorship for test txns |

**Exit Criteria:** Users can connect a wallet or sign in with email → smart wallet auto-created. Balance widget renders. Existing app fully functional. Learner pays zero gas on testnet.

---

### Phase 2 — Token & Credentials (Weeks 4–6)
**Goal:** Deploy MRL token and CourseNFT on testnet; connect existing lesson completions to on-chain rewards.

| Task                                      | Details                                              |
| ----------------------------------------- | ---------------------------------------------------- |
| Deploy MRL ERC-20 (testnet)                       | Solidity contract, fixed supply, GameVault as minter                                                       |
| Deploy CourseNFT ERC-5192 (testnet)               | Soul-bound NFT contract with on-chain metadata                                                             |
| Deploy BadgeAndCosmeticNFT ERC-1155 (testnet)     | Multi-token contract; define token IDs for each achievement badge type and cosmetic category               |
| Connect lesson completion to NFT mint + batch op  | Completion triggers ERC-4337 UserOperation: CourseNFT mint + MRL reward + achievement badge in one call   |
| Add CourseNFT + badge collection to Profile        | Profile shows soul-bound CourseNFTs (ERC-5192) and achievement badges / cosmetics (ERC-1155) in one grid  |
| MRL transaction log on Profile                    | List of earn/spend events with timestamps                                                                  |

**Exit Criteria:** Completing a lesson on testnet fires one UserOperation that mints a soul-bound NFT, credits MRL, and awards any milestone badge — learner pays zero gas.

---

### Phase 3 — ZK Learning Engine (Weeks 7–10)
**Goal:** Make quiz completion cryptographically verified with ZK-proofs; deploy GameVault.

| Task                                    | Details                                                       |
| --------------------------------------- | ------------------------------------------------------------- |
| Write Circom quiz circuit               | Circuit takes answers + question IDs, outputs pass/fail proof |
| Integrate snarkjs for browser proof gen | Async proof generation with loading spinner in UI             |
| Deploy GameVault contract               | ZK Verifier module + cooldown gates                           |
| Server-side time-lock service           | Per-session timer; quiz tab disabled until min duration met   |
| 50+ question pool per lesson            | Expand existing quiz questions; randomization by wallet seed  |
| Wire ZK-proof to reward release         | Proof → GameVault → NFT mint + MRL reward                     |

**Exit Criteria:** Quiz answers never leave the browser. On-chain proof check gates every reward.

---

### Phase 4 — Moral Game Engine & MAS (Weeks 11–14)
**Goal:** Build scenario gameplay, MAS scoring, and reward multiplier system.

| Task                              | Details                                                           |
| --------------------------------- | ----------------------------------------------------------------- |
| Build Moral Dilemma Player UI     | Card-based scenario display with A/B/C choice buttons             |
| Create 300+ scenario library      | Fayah provides initial dilemmas; stored on IPFS                   |
| Decision Engine + MAS Calculator  | MAS delta per choice; weighted scoring; 0–100 range               |
| Consistency Tracker               | Cross-session coherence reward                                    |
| MAS Multiplier applied to all MRL | 1x / 1.5x / 2x applied at GameVault level                         |
| Daily Check-In System             | On-chain claim; streak counter; smart contract enforces 1-per-day |
| MAS History Graph on Profile      | Chart.js or Recharts line graph                                   |
| Leaderboard Service               | Redis-cached; pillar rankings; weekly + all-time tabs             |

**Exit Criteria:** Playing scenarios changes MAS. MAS multiplier visibly affects MRL rewards.

---

### Phase 5 — DAO & Educator Portal (Weeks 15–18)
**Goal:** Launch community governance and educator contribution system.

| Task                                    | Details                                                      |
| --------------------------------------- | ------------------------------------------------------------ |
| Deploy MVFN DAO (OpenZeppelin Governor) | MRL-weighted voting, 7-day proposal window                   |
| Build DAO Governance Panel in Community | List proposals, vote UI, proposal detail view                |
| Build Educator Portal                   | Course submission form; 150 MRL fee; IPFS upload for content |
| Royalty Distributor contract            | Auto-pays 5% of student reward to educator wallet            |
| Educator submission queue in admin      | Pending proposals visible before DAO vote                    |

**Exit Criteria:** DAO vote can approve a course. Educator earns royalty on every completion.

---

### Phase 6 — Infrastructure & B2B API (Weeks 19–22)
**Goal:** Harden the backend, migrate content to IPFS, launch B2B API.

| Task                           | Details                                                    |
| ------------------------------ | ---------------------------------------------------------- |
| Migrate lesson content to IPFS | Upload all 20 lessons + 300 scenarios; store CIDs on-chain |
| Deploy The Graph subgraph      | Index NFT mints, reward claims, DAO activity               |
| Build Node.js + GraphQL API    | Serve profile, community, analytics, B2B data              |
| PostgreSQL schema finalization | Users, MAS history, posts, educator queue                  |
| Redis caching layer            | Sessions, leaderboard cache, rate limiter                  |
| B2B API endpoints              | Auth by ETH payment; credential report endpoint            |
| B2B API documentation          | OpenAPI spec for employer integration                      |

**Exit Criteria:** All lesson content loads from IPFS. B2B API returns valid credential reports.

---

### Phase 7 — Security, Audit & Launch (Weeks 23–26)
**Goal:** Harden security, pass third-party audit, go to mainnet.

| Task                              | Details                                                  |
| --------------------------------- | -------------------------------------------------------- |
| Integrate Proof of Humanity       | PoH verification flow; badge on profile; Sybil rejection |
| Gitcoin Passport gating           | Passport score check on reward tier assignment           |
| Behavioral analysis module        | Answer-speed flags; bot click pattern detection          |
| OpenZeppelin smart contract audit | Submit all contracts for full audit                      |
| ZK circuit third-party review     | External ZK specialist reviews Circom circuits           |
| Bug bounty program launch         | Immunefi or equivalent; scope: all deployed contracts    |
| Mainnet deployment on Base        | Deploy all contracts; migrate testnet learners           |
| Production monitoring setup       | On-chain event alerts; API uptime monitoring             |

**Exit Criteria:** Audit report issued. Zero critical findings unresolved. Mainnet live.

---

## 9. Token Economy Specification

### MRL Earn Table

| Action                                | Base MRL Reward | Notes                                 |
| ------------------------------------- | --------------- | ------------------------------------- |
| Complete a Foundation lesson          | 50 MRL          | × MAS multiplier                      |
| Complete an Applied lesson            | 80 MRL          | × MAS multiplier                      |
| Complete an Advanced lesson           | 120 MRL         | × MAS multiplier                      |
| Win a moral scenario                  | 5–25 MRL        | Scales by difficulty × MAS multiplier |
| Daily check-in                        | 2 MRL/day       | Streak bonus: +0.1/day, cap 30 days   |
| Peer mentoring session                | 10 MRL          | Per verified session                  |
| Community reflection post (10+ likes) | 5 MRL           | Once per post                         |

### MRL Spend Table

| Action                         | MRL Cost    | Burn Impact               |
| ------------------------------ | ----------- | ------------------------- |
| Unlock premium scenario pack   | 200 MRL     | 10% burned                |
| DAO governance vote            | 50 MRL      | 10% burned                |
| Cosmetic NFT (title / frame)   | 100–500 MRL | 10% burned                |
| Educator course submission fee | 150 MRL     | 10% burned or to treasury |

### Emission & Supply Controls

- **Total supply:** Fixed; no unlimited minting — **Working assumption: 100M–500M MRL at genesis** (final number to be confirmed by Phase 2 kickoff — see OQ-2; treasury sizing and minting cap in smart contract depend on this decision)
- **Reward pool:** Funded from protocol treasury at launch
- **Emission halving:** Every 2 years, block reward halves
- **Burn pressure:** 10% of all MRL spent → permanently removed from supply
- **Royalty:** 5% of student reward goes to course educator (paid from reward, not extra mint)

### MAS Multiplier Table

| MAS Range | MRL Multiplier |
| --------- | -------------- |
| 0 – 33    | 1.0×           |
| 34 – 66   | 1.5×           |
| 67 – 100  | 2.0×           |

---

## 10. Out of Scope — v1.0

The following items are **explicitly excluded** from the v1.0 dApp release:

| Item                                 | Reason                                                                    |
| ------------------------------------ | ------------------------------------------------------------------------- |
| Mobile native app (iOS / Android)    | PWA approach sufficient for v1.0; native app in v2.0 roadmap              |
| MRL on centralized exchanges         | Token utility and on-platform use established first                       |
| Cross-chain bridge (non-Base chains) | Single-chain simplicity is preferred for launch; bridge in v2.0           |
| AI-generated moral scenarios         | Human-authored by Fayah and community for authenticity; AI assist in v2.0 |
| Video content hosting (own CDN)      | Video refs link to external platforms; owned CDN in v2.0                  |
| Direct fiat on-ramp integration      | Users use existing wallets; on-ramp partners in v2.0                      |
| Institutional bulk licensing         | B2B API covers employer verification; bulk licensing in v2.0              |

---

## 11. Success Metrics

### Launch Targets (6 months post-mainnet)

| Metric                       | Target        |
| ---------------------------- | ------------- |
| Wallets connected            | 10,000        |
| CourseNFTs minted            | 25,000        |
| MRL rewards distributed      | 5,000,000 MRL |
| DAO proposals voted on       | 20+           |
| Educator courses approved    | 10+           |
| B2B API paying customers     | 5+            |
| Daily active learners        | 1,000+        |
| Average MAS score (platform) | ≥ 55          |

### Health Indicators

| Signal                                 | Healthy               | Warning     |
| -------------------------------------- | --------------------- | ----------- |
| ZK-proof generation success rate       | > 98%                 | < 95%       |
| Sybil detection block rate             | < 2% of attempts      | > 5%        |
| Smart contract audit critical findings | 0                     | Any         |
| Reward pool runway                     | > 24 months           | < 12 months |
| Lesson completion rate                 | > 60% starts → finish | < 40%       |

---

## 12. Open Questions

| #    | Question                                                                                                     | Owner              | Deadline        |
| ---- | ------------------------------------------------------------------------------------------------------------ | ------------------ | --------------- |
| OQ-1 | Final decision: Base vs. Optimism as primary chain?                                                          | Fayah + Dev Lead   | Phase 1 kickoff |
| OQ-2 | What is the total MRL supply at genesis?                                                                     | Fayah + Tokenomics | Phase 2 kickoff |
| OQ-3 | Who provides the initial 300+ moral scenario library? Is Fayah authoring all, or opening to community early? | Fayah              | Phase 4 kickoff |
| OQ-4 | Proof of Humanity integration — WorldCoin, Proof of Humanity v2, or BrightID?                                | Dev Lead           | Phase 3 kickoff |
| OQ-5 | What is the DAO quorum threshold at launch? Who holds founding governance votes?                             | Fayah              | Phase 5 kickoff |
| OQ-6 | Bug bounty budget — what is the max payout for a critical smart contract vulnerability?                      | Fayah              | Phase 7 kickoff |
| OQ-7 | What is the B2B API pricing model — flat monthly fee, per-query, or ETH-per-request?                         | Fayah              | Phase 6 kickoff |
| OQ-8 | Will existing localStorage progress data be migrated to on-chain credentials for early adopters?             | Dev Lead           | Phase 2 kickoff |

---

## 13. Appendix — Glossary

| Term                  | Definition                                                                                            |
| --------------------- | ----------------------------------------------------------------------------------------------------- |
| **MRL**               | MoralToken — the native ERC-20 reward and governance token of the MVFN platform                       |
| **MAS**               | Moral Alignment Score — a 0–100 score tracking a learner's moral reasoning coherence                  |
| **CourseNFT**         | Soul-bound ERC-5192 token minted on lesson completion; non-transferable credential                    |
| **ZK-Proof**          | Zero-Knowledge Proof — cryptographic proof that an answer is correct without revealing the answer     |
| **Soul-bound**        | An NFT that is permanently tied to one wallet and cannot be transferred or sold                       |
| **Circom**            | A circuit programming language used to write ZK-proof circuits                                        |
| **snarkjs**           | JavaScript library that generates ZK-proofs (SNARK proofs) in the browser                             |
| **GameVault**         | MVFN's core smart contract that holds the reward pool and validates ZK-proofs before paying out MRL   |
| **DAO**               | Decentralized Autonomous Organization — a community-governed smart contract system                    |
| **IPFS**              | InterPlanetary File System — decentralized content storage indexed by content hash (CID)              |
| **The Graph**         | A blockchain indexing protocol that enables fast queries of on-chain events                           |
| **ERC-1155**          | Ethereum multi-token standard supporting fungible, semi-fungible, and non-fungible tokens in one contract; enables batch minting |
| **ERC-4337**          | Ethereum Account Abstraction standard — turns user accounts into smart contracts, enabling gasless txs, social recovery, and batch operations without protocol changes |
| **Account Abstraction (AA)** | Paradigm where a user's account is a smart contract wallet with programmable logic, removing the need for a seed phrase or holding ETH for gas |
| **Paymaster**         | ERC-4337 contract that sponsors gas fees on behalf of users, enabling gasless transactions funded from the protocol treasury |
| **Bundler**           | ERC-4337 infrastructure node that collects UserOperations off-chain and submits them to the EntryPoint contract on-chain |
| **UserOperation**     | ERC-4337's unit of user intent — a pseudo-transaction that Bundlers process through the EntryPoint contract |
| **ERC-5192**          | Ethereum token standard for "soul-bound" (locked/non-transferable) NFTs                               |
| **Base**              | Coinbase's Ethereum L2 — low-fee chain built on the OP Stack                                          |
| **Proof of Humanity** | A Sybil-resistance protocol that verifies one wallet = one real human                                 |
| **Gitcoin Passport**  | A decentralized identity score aggregating web3 reputation stamps                                     |
| **ENS**               | Ethereum Name Service — maps .eth human-readable names to wallet addresses                            |
| **Livity**            | Rastafari term for a way of living aligned with natural and moral principles; core to MVFN philosophy |
| **Moral Pillar**      | One of the 20 foundational moral values defined in the MVFN framework by Fayah J.A. Henry             |
| **Overstanding**      | MVFN/Rastafari term for deep comprehension; used in place of "understanding"                          |

---

*PRD generated using BMAD Method v6 — Breakthrough Method for Agile AI-Driven Development*  
*MVFN dApp — "Moral is the Leader" — © Fayah J.A. Henry 2026*
