# MVFN — Moral Value Foundation Network
## Web3 Play-to-Earn Architecture

> *"Moral is the Leader"* — A teaching platform for moral growth, oneness, and community.
> Built on Ethereum L2 · Soul-bound credentials · MRL token rewards

---

## Architecture Overview

```
MVFN Platform (fmckenzie05.github.io/MVFN)
│
├── Layer 1 — Frontend (React App)
├── Layer 2 — Identity & Auth
├── Layer 3 — Learning Engine
├── Layer 4 — Moral Game Engine
├── Layer 5 — Blockchain (Ethereum L2)
├── Layer 6 — Backend / API
├── Layer 7 — Storage
└── Layer 8 — Security & Anti-Cheat
```

---

## Layer 1 — Frontend (React App)

> The existing MVFN UI extended with Web3 wallet hooks via **wagmi** + **RainbowKit**

```
Frontend
│
├── Dashboard                         [existing]
│   ├── MRL Token Balance Widget      [new]
│   ├── Moral Alignment Score (MAS)   [new]
│   ├── Lesson Progress (0/20)        [existing]
│   └── Streak Counter                [new]
│
├── Learn                             [existing → expanded]
│   ├── 20 Moral Pillar Lessons       [existing]
│   ├── Time-Lock UI                  [new] — enforces min session time before quiz
│   ├── ZK-Quiz Interface             [new] — randomized questions, answers stay private
│   └── CourseNFT Claim Button        [new] — triggers on-chain mint after passing
│
├── Game / Scenarios                  [new]
│   ├── Moral Dilemma Player          [new] — ethical scenario engine
│   ├── MAS Meter                     [new] — alignment score + multiplier preview
│   └── Daily Check-In               [new] — 2 MRL/day streak bonus
│
├── Community                         [existing → expanded]
│   ├── Moral Community Feed          [existing]
│   ├── Pillar Tags (Order, Integrity…)[existing]
│   ├── DAO Governance Panel          [new] — vote on courses, scenarios, treasury
│   └── Educator Portal               [new] — submit courses, earn MRL royalties
│
├── Network                           [existing]
│   ├── Connections & Mentorship      [existing]
│   └── Peer Teaching Rewards         [new] — 10 MRL per mentoring session
│
├── Profile                           [existing → expanded]
│   ├── Wallet Address / ENS Name     [new]
│   ├── CourseNFT Badge Collection    [new] — soul-bound credentials displayed
│   ├── MAS History Graph             [new]
│   └── MRL Balance & Transaction Log [new]
│
└── Wallet Connect Modal              [new]
    ├── MetaMask
    ├── WalletConnect
    └── Coinbase Wallet
```

---

## Layer 2 — Identity & Auth

> Hybrid Web2 login + Web3 wallet · Sybil resistance · 1-person-1-wallet enforcement

```
Identity & Auth
│
├── Web2 Auth (existing)              [existing]
│   ├── Email / Social Login
│   └── @guest Session Handling
│
├── Web3 Wallet Auth                  [new]
│   ├── Sign-message to link wallet to account
│   └── Session token tied to wallet address
│
├── ENS Integration                   [new]
│   └── Display .eth name on profile instead of 0x address
│
├── Proof of Humanity                 [new — CRITICAL]
│   ├── 1-per-person enforcement
│   └── Blocks Sybil wallet farms
│
└── Gitcoin Passport                  [new]
    ├── Reputation score per wallet
    └── Gates higher-tier reward tiers
```

---

## Layer 3 — Learning Engine

> Course delivery · ZK-verified completion · anti-cheat · credential issuance

```
Learning Engine
│
├── Course Content CMS
│   ├── 20 Moral Pillar lessons stored on IPFS
│   └── JSON lesson format (text, video, reflection prompts)
│
├── Time-Lock Service                 [anti-cheat]
│   ├── Server-side session timer per lesson
│   └── Minimum duration enforced before quiz unlocks
│
├── Question Pool Engine              [anti-cheat]
│   ├── 50+ questions per lesson stored on IPFS
│   └── Randomized per-wallet selection each attempt
│
├── ZK-Proof Generator                [anti-cheat — CRITICAL]
│   ├── Circom circuits
│   ├── snarkjs — client-side proof generation in browser
│   ├── Answers never sent to server or chain
│   └── Verifier Contract — on-chain proof check before reward
│
├── Completion Oracle
│   ├── Signs completion attestation
│   └── Triggers CourseNFT mint + MRL reward release
│
└── Educator Submission Queue
    ├── Community-created course submissions
    └── Pending DAO vote for approval
```

---

## Layer 4 — Moral Game Engine

> Scenario engine · Moral Alignment Score · reward multipliers · daily engagement

```
Moral Game Engine
│
├── Scenario Library
│   ├── 300+ ethical dilemmas stored on IPFS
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
├── Reward Multiplier Engine          [P2E core]
│   ├── MAS 0–33   → 1.0x MRL reward rate
│   ├── MAS 34–66  → 1.5x MRL reward rate
│   └── MAS 67–100 → 2.0x MRL reward rate
│
├── Daily Check-In System
│   ├── 2 MRL/day base reward
│   └── Streak bonus: +0.1 MRL per consecutive day (cap: 30 days)
│
└── Leaderboard Service
    ├── MAS rankings by pillar
    └── Top moral reasoners — weekly + all-time
```

---

## Layer 5 — Blockchain Layer

> Ethereum L2 (Base or Optimism) · Low gas fees · Smart contracts

```
Blockchain Layer — Ethereum L2
│
├── MoralToken (MRL)                  [ERC-20]
│   ├── Governance + reward token
│   ├── Deflationary supply
│   │
│   ├── Reward Pool
│   │   ├── Funded by protocol treasury
│   │   └── Emission schedule (halving every 2 years)
│   │
│   └── Burn Mechanism
│       └── 10% of all MRL spent is burned
│
├── CourseNFT                         [ERC-5192 — Soul-bound]
│   ├── Non-transferable, tied to wallet permanently
│   ├── Issued on verified course completion
│   │
│   ├── On-chain Metadata
│   │   ├── Course title + pillar tag
│   │   ├── Score achieved
│   │   ├── Completion date + timestamp
│   │   └── Wallet address
│   │
│   └── Public Verification Endpoint
│       └── Employers / institutions verify credential on-chain
│
├── GameVault Contract
│   ├── Holds staked tokens
│   ├── Distributes MRL rewards
│   │
│   ├── ZK Verifier Module
│   │   └── Validates proof before releasing MRL
│   │
│   └── Cooldown Gates
│       └── Prevents rapid-fire reward farming loops
│
├── MVFN DAO Contract                 [OpenZeppelin Governor]
│   ├── MRL-weighted voting
│   ├── 7-day proposal window
│   │
│   ├── Course Approval Proposals
│   │   └── Community votes on educator-submitted content
│   │
│   └── Royalty Distributor
│       └── Auto-pays educators per student completion (5% of reward)
│
└── Cosmetic NFTs                     [ERC-721 — Transferable]
    ├── Profile titles + frames
    ├── Pillar badges (decorative, not credential)
    └── Purchasable with MRL
```

---

## Layer 6 — Backend / API Layer

> Node.js services · event indexing · off-chain computation · B2B integrations

```
Backend / API Layer
│
├── REST + GraphQL API
│   ├── Node.js + Express
│   └── Serves all frontend data requests
│
├── The Graph Subgraph
│   ├── Indexes on-chain events in real-time
│   └── Fast queries: NFT mints, reward claims, DAO votes
│
├── Event Listener Service
│   ├── Watches: NFT mints, reward claims, DAO votes
│   └── Triggers: UI updates, notifications, leaderboard refresh
│
├── Analytics Service
│   ├── MAS trends across user base
│   ├── Course completion rates per pillar
│   └── Community engagement metrics
│
├── B2B API                           [revenue stream]
│   ├── Companies pay ETH to access
│   ├── Input: candidate wallet address
│   └── Output: credential report (courses completed + MAS score)
│
└── i18n Service                      [existing]
    └── US / JM / ES language routing
```

---

## Layer 7 — Storage Layer

> Decentralized content + traditional database for off-chain state

```
Storage Layer
│
├── IPFS + Filecoin
│   ├── Course lesson content (text, video refs)
│   ├── Moral scenario library (300+ dilemmas)
│   └── CourseNFT metadata JSONs
│
├── PostgreSQL
│   ├── User profiles + account data
│   ├── MAS history per wallet
│   ├── Community posts + reflections
│   └── Educator submissions queue
│
├── Redis Cache
│   ├── Session data
│   ├── Leaderboard state (refresh every 5 min)
│   └── Rate limiting per wallet
│
└── Ethereum L2 State (on-chain)
    ├── MRL token balances
    ├── CourseNFT ownership registry
    └── DAO proposal + vote records
```

---

## Layer 8 — Security & Anti-Cheat Layer

> Protecting reward authenticity and preventing gaming of the system

```
Security & Anti-Cheat
│
├── ZK-Proof System                   [CRITICAL]
│   ├── Circom circuits for quiz completion
│   ├── snarkjs client-side proof generation
│   ├── Answers never exposed on-chain or server
│   └── On-chain verifier contract gates all rewards
│
├── Proof of Humanity                 [CRITICAL]
│   ├── 1 wallet per verified real person
│   └── Blocks Sybil attack wallet farms
│
├── Behavioral Analysis
│   ├── Answer speed monitoring (too fast = flag)
│   ├── Click pattern analysis (bot detection)
│   └── Wallet activity graph analysis
│
├── On-chain Time Locks
│   ├── Smart contract enforces min time between reward claims
│   └── Cooldown period after each course completion
│
├── Gitcoin Passport Gating
│   └── Passport score threshold for higher-tier rewards
│
└── Smart Contract Audits
    ├── OpenZeppelin audit before mainnet deploy
    └── Bug bounty program post-launch
```

---

## Token Economy

### How Players Earn MRL

| Action | MRL Reward |
|---|---|
| Complete a Foundation lesson | 50 MRL |
| Complete an Applied lesson | 80 MRL |
| Complete an Advanced lesson | 120 MRL |
| Win a moral scenario | 5–25 MRL |
| Daily check-in streak | 2 MRL/day |
| Peer mentoring session | 10 MRL |
| Community reflection post (liked 10+) | 5 MRL |

> All rewards multiplied by MAS multiplier (1x–2x based on Moral Alignment Score)

### How Players Spend MRL

| Action | MRL Cost |
|---|---|
| Unlock premium scenario packs | 200 MRL |
| DAO governance vote | 50 MRL |
| Cosmetic NFT titles / frames | 100–500 MRL |
| Educator course submission fee | 150 MRL |

> **10% of all MRL spent is burned** → deflationary pressure over time

---

## Key Data Flows

### Flow 1 — Course Completion → MRL Earn
```
User opens lesson
    → Time-lock starts server-side timer
    → User reads / watches content (min time enforced)
    → Randomized quiz served (50+ question pool, per-wallet seed)
    → User answers quiz (≥75% to pass)
    → ZK-proof generated client-side (snarkjs)
    → Proof submitted to GameVault contract
    → Contract verifies proof on-chain
    → CourseNFT minted to wallet (soul-bound)
    → MRL tokens × MAS multiplier released to wallet
```

### Flow 2 — Moral Scenario → MAS + Reward
```
Game engine serves ethical dilemma
    → User selects choice (A / B / C)
    → Decision Engine calculates MAS delta
    → Consistency Tracker checks prior choices
    → MAS score updated (0–100)
    → MRL multiplier recalculated (1x–2x)
    → Small MRL reward sent on-chain
```

### Flow 3 — Community → DAO Governance
```
Educator writes new course content
    → Submits via Educator Portal (costs 150 MRL)
    → Proposal posted to DAO contract
    → MRL holders vote within 7-day window
    → Quorum reached → course added to Learn page
    → Educator earns 5% royalty on every student completion
```

### Flow 4 — B2B Employer Verification
```
Company pays ETH to access B2B API
    → Submits candidate wallet address
    → API queries on-chain CourseNFT registry
    → Returns credential report:
        · Courses completed + scores
        · Moral Alignment Score history
        · Completion timestamps
    → Soul-bound = impossible to fake, buy, or transfer
```

---

## Full Tech Stack

| Category | Technology | Rationale |
|---|---|---|
| Frontend | React + wagmi + RainbowKit | Wallet connection, on-chain hooks |
| Blockchain | Ethereum L2 — Base or Optimism | Low gas fees make micro-rewards viable |
| Smart Contracts | Solidity + OpenZeppelin | Battle-tested, auditable standards |
| Reward Token | ERC-20 (MRL) | Standard fungible token |
| Credentials | ERC-5192 Soul-bound NFT | Non-transferable, prevents credential selling |

| ZK Proofs | Circom + snarkjs | Private quiz completion verification |
| Sybil Resistance | Proof of Humanity + Gitcoin Passport | 1-person-1-wallet enforcement |
| Chain Indexing | The Graph | Fast on-chain event queries for UI |
| Content Storage | IPFS + Filecoin | Decentralized, censorship-resistant lessons |
| Database | PostgreSQL + Redis | Off-chain state, caching, rate limiting |
| Backend | Node.js + Express + GraphQL | Flexible API layer |
| Governance | OpenZeppelin Governor | Standard audited DAO framework |
| Identity | ENS (Ethereum Name Service) | Human-readable wallet names on profiles |

---

## What's Existing vs. New

| Feature | Status |
|---|---|
| Dashboard, Learn, Community, Network, Profile pages | ✅ Existing |
| 20 Moral Pillar lesson structure | ✅ Existing |
| Community feed + pillar tags | ✅ Existing |
| Language switcher (US / JM / ES) | ✅ Existing |
| Wallet Connect + Web3 auth | 🆕 New |
| ZK-quiz + time-lock anti-cheat | 🆕 New |
| MRL ERC-20 token + GameVault | 🆕 New |
| Soul-bound CourseNFT credentials | 🆕 New |
| Moral scenario game engine + MAS | 🆕 New |
| DAO governance panel | 🆕 New |
| Educator portal + royalties | 🆕 New |
| B2B employer verification API | 🆕 New |
| Proof of Humanity / Sybil resistance | 🆕 New |

---

*MVFN Architecture v1.0 — Built on Ethereum L2 · "Moral is the Leader"*
MVFN_Architecture.md
Displaying MVFN_Architecture.md.