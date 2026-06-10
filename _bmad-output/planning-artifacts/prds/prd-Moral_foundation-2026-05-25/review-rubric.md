# PRD Quality Review — MVFN App → dApp Transformation

## Overall verdict

The PRD is structurally mature and unusually honest for a launch-stage Web3 product: it names real open questions, distinguishes MUST from SHOULD rigorously, and gives downstream agents (UX, architect, story writer) enough signal to start work. However, three areas carry genuine delivery risk: the token economy is missing its most critical number (total genesis supply), the ZK-proof system has a technical incoherence that could invalidate FR-4 as written, and the DAO cold-start problem is unresolved in a way that will block Phase 5 exit. Fixing these three items upgrades the PRD from "ready for architect review with caveats" to genuinely launch-ready.

---

## Decision-readiness — adequate

The PRD does the heavy lifting most Web3 PRDs skip: it names chain selection, explains the reason (gas fees / OP Stack familiarity), and parks the final call as OQ-1 with a named owner and deadline. The Open Questions table (§12) is a genuine action log, not a decoration — each OQ has an owner, a deadline phase, and a concrete question. That earns credit.

However, three decisions are missing that a launch-stage PM or architect needs before Phase 2–3 work can be scoped:

First, the total MRL supply at genesis (OQ-2) is listed as open, but §9 builds an entire emission, burn, and royalty model without anchoring it. The halving schedule is meaningless without knowing the starting number. An architect sizing the treasury contract, an auditor reviewing minting permissions, and a tokenomics reviewer all need this number. The PRD should at minimum bracket it (e.g., "working assumption: 100M MRL; final TBD Phase 2") so downstream specs can proceed with a flagged assumption rather than a void.

Second, the DAO cold-start is structurally unresolved. FR-6.2 mandates MRL-weighted voting, but at mainnet launch (end of Phase 7), learners will have earned MRL through lessons. The founding governance question — who holds votes before the community has accrued meaningful MRL balances — is named only in OQ-5 and deferred to Phase 5. An architect designing the Governor contract must know whether there is a founding multisig, a timelock controller override, or a genesis airdrop to bootstrap quorum. Without this, the MVFN DAO contract cannot be spec'd.

Third, FR-8.1 says companies "pay ETH to access the B2B API," but OQ-7 flags the pricing model as open until Phase 6. A decision this late in a 26-week plan means the B2B API was scoped, built, and nearly shipped before anyone knows if it is per-query, flat-fee, or ETH-per-request. This is not a Phase 6 question; it is a Phase 1 product question that happens to be deferred. Flag it as a blocking assumption or move the deadline.

### Findings

- **high** Missing genesis supply brackets (§9, OQ-2) — The token economy spec in §9 defines rates, multipliers, burn percentages, and a halving schedule without anchoring to a total supply. Downstream tokenomics modelling, smart contract minting cap, and treasury sizing are all blocked. *Fix:* Add a working assumption bracket (e.g., "Working assumption: 100M–500M MRL; final number resolved by Phase 2 kickoff — see OQ-2") directly in §9 so the architect can proceed with a flagged placeholder.
- **high** DAO cold-start unresolved at architectural decision point (§7, FR-6, OQ-5) — The OpenZeppelin Governor contract requires knowing whether founding governance uses a multisig override, a genesis token distribution, or a timelock before the community accrues voting weight. This must be decided before the Phase 5 contract is spec'd, but OQ-5 is only flagged for Phase 5 kickoff — by then the architecture is already drafted. *Fix:* Add a `[ASSUMPTION]` to FR-6: "Founding governance: a 3-of-5 multisig holds temporary veto power until 1,000 unique wallets have voted. Final model to be confirmed OQ-5."
- **medium** B2B pricing decision deferred too late (FR-8.1, OQ-7) — The API is built in Phase 6 but the pricing model is not decided until Phase 6 kickoff. Auth mechanism (ETH payment) and metering (per-query vs. flat fee) affect contract design and off-chain billing infrastructure. *Fix:* Move OQ-7 deadline to Phase 3 kickoff and add a working assumption (e.g., "Default: per-query ETH payment via smart contract prepay").
- **low** Chain fallback (OQ-1 / §7) is named but has no consequence mapping — The PRD says "fallback: Optimism" but does not state what triggers a fallback or what contracts would need redeployment. *Fix:* Add one sentence: "Fallback triggered if Base Sepolia testnet is unavailable for > 2 consecutive weeks in Phase 1; contracts are portable, no architectural change required."

---

## Substance over theater — adequate

The personas in §3 are thin by the rubric's standard — they name roles (Learner, Educator, Employer, DAO Voter) but give no named protagonists, no behavioral texture, and no journey context that a UX designer could translate into wireframe constraints. The Learner's age range (14–100) is so wide as to be non-operational: a 16-year-old in Kingston encountering a wallet connection modal has a radically different failure mode than a 45-year-old HR manager querying the B2B API. The PRD does not segment these.

That said, the "Why Blockchain / Why Now" table in §2 is genuinely earned — it maps six concrete problems to six specific solutions with named mechanisms. This is not vision theater; it is a falsifiable argument. The strategic goals in §2 are likewise concrete enough that a PM could check them against the success metrics in §11.

The NFRs (§5) are a mixed bag. NFR-1 (Performance) has real, testable targets — sub-3-second page load, sub-10-second ZK generation, sub-500ms Graph query. These are strong. NFR-2 (Security) and NFR-3 (Scalability) are more generic: "all smart contracts audited" and "architecture supports 100,000+ concurrent learners" are aspirations without verification criteria. NFR-3.1 in particular is theater — stating a concurrency target without specifying how it is validated (load test? which service? which bottleneck?) gives an architect nothing to design to.

The success metrics in §11 are reasonable launch targets (10K wallets, 25K NFTs in 6 months) and the health indicator table with warning thresholds is a genuine signal, not boilerplate.

### Findings

- **high** Personas lack protagonist texture for UX sourcing (§3) — No named protagonists, no behavioral scenario, no failure mode differentiation across the 14–100 age range. A UX designer cannot produce a journey map from "all people (14–100)." *Fix:* Add 2–3 named protagonist micro-profiles (e.g., "Amara, 17, Kingston — mobile-only, no prior crypto wallet; Marcus, 34, Toronto — HR manager querying B2B API"). These are load-bearing for UX.
- **medium** NFR-3.1 concurrency target unverifiable as written (§5, NFR-3.1) — "Architecture supports 100,000+ concurrent learners" has no attached test method, no bottleneck identification, and no service boundary. *Fix:* Add a verification note: "Validated by: load test against Node.js API layer targeting 10K RPS; ZK-proof generation is client-side and does not load server."
- **low** NFR-4.4 WCAG 2.1 AA is a declaration, not a requirement (§5) — No testing methodology, no tool named, no audit scheduled. *Fix:* Add "Validated by axe-core CI scan + manual screen-reader test pre-launch."

---

## Strategic coherence — strong

The strategic arc is coherent and unusually well-constructed for a Web3 PRD. The core thesis — moral credentials should be tamper-proof, self-sovereign, and rewarding — maps cleanly from the "Why Blockchain" table (§2) through the FR groups (FR-3 credentials, FR-4 anti-cheat, FR-2 rewards) to the success metrics (§11: NFT count, wallet count, MAS average). The MAS multiplier is a particularly elegant design: it uses gameplay to drive both product stickiness and reward calibration, serving the anti-farming and engagement goals simultaneously.

The DAO + Educator Portal combination (FR-6, FR-7) is strategically coherent with the mission of community ownership — courses approved by token holders, royalties auto-distributed, educator reputation on-chain. The B2B API (FR-8) is a clean monetization path that does not compromise the decentralization thesis because it reads immutable on-chain records rather than creating a privileged data store.

One coherence gap: Strategic Goal 4 ("Generate sustainable revenue — B2B API and cosmetic NFT market") does not appear in the success metrics (§11). There is no revenue metric. The 5+ B2B customers target is an activity metric, not a revenue metric. If this is a launch-stage product with a revenue thesis, the PRD should name a revenue target or explicitly defer it.

The counter-metrics are absent. What does "too much farming" look like as a metric? What Sybil block rate signals the anti-cheat is working correctly vs. blocking legitimate learners? The health indicator table partially addresses this (Sybil block rate < 2% = healthy, > 5% = warning) but the MAS gaming vector — learners deliberately cycling answers to optimize multiplier — has no counter-metric.

### Findings

- **medium** Revenue goal has no metric in §11 (Strategic Goal 4 vs. §11) — Sustainable revenue is a stated strategic goal but no revenue target appears in launch metrics. *Fix:* Add a revenue metric row: "B2B API revenue (6-month target): $X MRR or ETH equivalent — TBD by OQ-7 resolution."
- **medium** MAS gaming attack has no counter-metric (§5 FR-5, §11) — A learner can systematically probe scenario choices to maximize MAS and thereby maximize MRL yield. The PRD names consistency tracking (FR-5.4) as a SHOULD but provides no detection threshold. *Fix:* Add a health indicator: "MAS inflation anomaly: > 15% of wallets at MAS 67+ within 30 days of account creation = suspected gaming; triggers Sybil review."

---

## Done-ness clarity — adequate

The functional requirements are well-structured with MoSCoW prioritization and specific enough for most features. Several stand out as genuinely testable: FR-4.6 (≥75% threshold), FR-2.4 (2 MRL/day, +0.1 streak, 30-day cap), FR-5.3 (exact MAS range breakpoints), FR-6.3 (7-day window). The Phase exit criteria (§8) are the best done-ness signal in the document — each phase has a clear binary pass/fail statement.

However, three areas have ambiguity that will cause engineer–PM rework:

FR-4 (ZK-Proof Quiz System) has a technical incoherence. FR-4.3 states "quiz answers never sent to server or written to blockchain." FR-4.4 states "GameVault smart contract verifies ZK-proof on-chain before releasing reward." A ZK-proof of correct answers requires that the circuit was compiled with the correct answers baked into the verification key, or that a trusted setup included them. For a 50+ question pool with per-wallet randomization (FR-4.1), either: (a) a new circuit is compiled per question set (impractical), (b) the correct answers are in the verification key derivable by a determined attacker, or (c) the "ZK-proof" here is actually a commitment scheme or hash-based proof, not a full ZK-SNARK. The PRD does not resolve this. An engineer implementing FR-4 will hit this ambiguity in week 7.

FR-2.7 says "10% of all MRL spent is burned." FR-7.2 says the educator submission fee is "burned or sent to treasury" (italics mine). The ambiguity of "or" makes the burn rate calculation nondeterministic and the deflation model unverifiable.

FR-9.1 (Proof of Humanity: one wallet per verified real person) and FR-1.5 (one wallet per account, server-side + PoH) are written as if PoH is already selected, but OQ-4 explicitly leaves the PoH provider open. The FR text should reflect the openness of this decision.

The Epics in §6 are substantive and include acceptance criteria, which is above-average for a PRD. The story tables in Epic 1 and 2 are clean and extractable. Epic 4 (DAO) includes "User spends 50 MRL to vote" — this conflicts with FR-6.2 which says voting power is MRL-weighted but does not say voting *costs* MRL. This is a spend mechanic described only in the Story and the Spend Table (§9) but not in FR-6. If voting costs 50 MRL (is burned or locked?), this has significant governance implications that belong in FR-6.

### Findings

- **critical** ZK-proof mechanism is technically incoherent as specified (FR-4.1, FR-4.2, FR-4.3, FR-4.4) — Per-wallet randomized question selection + client-side ZK-proof + on-chain verification is architecturally underspecified. The verification key derivation, trusted setup, and answer-set commitment scheme are not described. An engineer cannot implement this without resolving the circuit design first. *Fix:* Add a `[ARCHITECTURE NOTE]` in FR-4: "ZK circuit design TBD in Phase 3 spike; options: (a) commit-reveal with hash-based proof, (b) single universal circuit with answer commitments embedded at content load time. Architect decision required before Phase 3 kickoff."
- **high** Voting cost mechanic missing from FR-6, present only in Epic 4 and §9 (§6 Epic 4, FR-6, §9) — "Spend 50 MRL to vote" is a significant governance design decision (it creates a pay-to-play dynamic and burn pressure) but it does not appear in FR-6. The DAO contract design depends on whether voting locks, burns, or simply requires a balance threshold. *Fix:* Add FR-6.7: "Casting a vote requires spending 50 MRL (burned); voting power within that spend is proportional to total MRL held."
- **high** FR-7.2 "burned or sent to treasury" is ambiguous (§4, FR-7.2) — The burn rate model in §9 requires consistency. "Or" makes the educator fee disposition nondeterministic. *Fix:* Decide and state: "Educator fee: 10% burned (consistent with FR-2.7); 90% to treasury."
- **medium** FR-9.1 references a decided PoH provider when OQ-4 is open (FR-9.1, OQ-4) — The FR reads as if PoH is selected but the choice of WorldCoin vs. PoH v2 vs. BrightID has meaningfully different UX and smart contract integration paths. *Fix:* Change FR-9.1 to: "A Sybil-resistance protocol (provider TBD: OQ-4) enforces one verified identity per wallet."
- **medium** Time-lock minimum duration not specified (FR-4.5) — "Server-side time-lock enforces minimum session duration before quiz unlocks" — what is the minimum duration? 5 minutes? 20 minutes? This is testable but the value is absent. *Fix:* Specify: "Minimum session duration: [X] minutes per lesson tier (Foundation / Applied / Advanced); exact values TBD Phase 3 but must be defined before circuit design."
- **low** Cooldown period duration not specified (FR-4.7) — "Cooldown period enforced on-chain between repeated attempts on same lesson" — duration missing. *Fix:* Add: "Cooldown: 24 hours per lesson per wallet (enforced by GameVault)."

---

## Scope honesty — strong

This is one of the PRD's genuine strengths. The Out of Scope section (§10) is explicit, has reasons for each exclusion, and names the version where each item may return (v2.0). This is not a generic disclaimer — it directly prevents downstream scope creep on mobile native app, CEX listing, cross-chain bridge, AI scenarios, own CDN, fiat on-ramp, and institutional bulk licensing.

The Open Questions table (§12) functions as an honest assumption register. Each OQ has a named owner and a deadline phase. This is rare and valuable.

The PRD does not use `[ASSUMPTION]` tags inline, relying instead on the OQ table. For a BMAD-Method document, inline `[ASSUMPTION]` tags where critical assumptions live in the FR text itself (e.g., FR-9.1 assuming PoH provider) would make the assumption surface more immediately visible to a downstream architect who reads §4 without reading §12 first.

The brownfield constraint is well-handled: §1 explicitly describes what exists today (React/Vite SPA, localStorage, the 20 pillars) and FR-1.4 and NFR-4.3 both mandate guest mode preservation. Phase 1's exit criteria ("Existing app fully functional") enforces non-regression. This is exactly correct for a brownfield transformation.

### Findings

- **medium** No inline `[ASSUMPTION]` tags in FR text (§4 generally) — Critical assumptions embedded in FRs (PoH provider, voting cost, burn disposition) are not flagged at their source. A downstream architect reading only §4 may miss that these have open dependencies. *Fix:* Add `[ASSUMPTION: see OQ-X]` inline tags at FR-7.2, FR-9.1, FR-6.2 (voting cost), and FR-2.8 (halving without supply anchor).
- **low** Phase 8 (post-mainnet iteration) is absent — The plan ends at mainnet launch (Phase 7). There is no stated process for what happens after: bug triage, DAO handoff, v2.0 scoping. For a launch-stage PRD this is acceptable, but noting "post-launch iteration governed by DAO" in §10 or §8 would close the loop.

---

## Downstream usability — adequate

The PRD is broadly clean for downstream extraction. FR IDs are contiguous within each group (FR-1.1 through FR-10.4 with no gaps). NFR IDs are contiguous (NFR-1.1 through NFR-5.3). The Glossary (§13) covers all primary acronyms used in the document. Epic acceptance criteria tables (§6) are clean and directly map to FR IDs.

However, there are three usability gaps that will cause friction in chain-top consumption:

The Epics in §6 are written at different granularities. Epics 1 and 2 have full acceptance criteria tables per story. Epics 3–7 have the same table format but some acceptance criteria are incomplete or vague ("Consistency bonus applied and shown" — shown where? on what component?). A story writer extracting Epic 3 stories will need to go back to FR-5 to get the actual behavior, which creates a round-trip. For a chain-top PRD, the epics should be self-contained enough to hand to a story writer without re-reading §4.

The Technical Architecture Notes (§7) reference `mvfn_architecture.md` as an external document. If that document does not yet exist (which is likely for a v1.0 PRD), any architect reading §7 will encounter a dead reference. The PRD should either inline the critical constraints or mark the reference as "[TO BE CREATED — Phase 1]."

The Glossary defines "Livity" and "Overstanding" — culturally significant terms for the platform — but neither appears anywhere in the FR text, the epics, or the success metrics. They are defined but unused in the operational content. If these concepts are load-bearing for content design or UX copy (likely given the mission), they need to surface in the FR or epic text. If they are purely cultural context, the glossary should note that explicitly.

FR-5.2 says "each choice maps to a MAS delta value" but does not specify how delta values are authored, stored, or governed. The 300+ scenario library (FR-5.1, FR-10.2) needs to be on IPFS, but who can update the delta mapping? DAO? Team only? This is a content governance gap that an architect building the GameVault must resolve.

### Findings

- **high** External architecture reference is likely a dead link (§7) — `mvfn_architecture.md` is referenced as if it exists, but this is a v1.0 PRD suggesting it does not. *Fix:* Change to: "Full architecture detail will live in `mvfn_architecture.md` — to be created by Architect in Phase 1. This section provides the binding constraints for that document."
- **medium** Epic acceptance criteria inconsistently self-contained (§6, Epics 3–7) — Story writers extracting Epics 3–7 must cross-reference §4 to get complete behavior. *Fix:* For each epic story, add a "Source FR" column or inline the missing specifics (e.g., MAS delta display location, consistency bonus calculation).
- **medium** MAS delta authoring and governance not specified (FR-5.2, FR-5.7, FR-10.2) — Who authors the MAS delta values for 300+ scenarios? Who can change them? This is a content integrity question with smart contract implications (if deltas are on-chain) and DAO implications (if changes require a vote). *Fix:* Add FR-5.8: "MAS delta values for each scenario are authored by the MVFN team at launch; changes post-launch require a DAO vote (FR-6.4)."
- **low** "Livity" and "Overstanding" defined but not operationalized (§13 vs. §4–§6) — These terms appear in the glossary but not in FRs, epics, or UX constraints. If they are core to content design, they need a reference. *Fix:* Either add a note in §1 ("Platform tone and content follow the Livity principles defined in §13") or remove from glossary and place in a separate cultural/brand document.
- **low** FR table columns inconsistent (§4) — FR-1 through FR-9 use three columns (ID, Requirement, Priority). NFR-2 through NFR-5 drop the Priority column. While NFRs not having MoSCoW is defensible, the inconsistency will cause parsing friction in automated tooling. *Fix:* Add a note: "NFRs are all MUST unless marked SHOULD" or restore Priority column.

---

## Shape fit — strong

The PRD correctly identifies and serves its three-layer audience: the product team (via FRs and epics), the architect (via §7 and phase plan), and downstream story writers (via §6 acceptance criteria). The brownfield context is handled correctly — §1 describes the existing app precisely enough that an architect can locate the codebase seams without reading the code. The transformation plan (§8) is sequenced by dependency rather than by feature group, which is appropriate for a brownfield → dApp migration.

The B2B employer persona is genuinely multi-stakeholder: the PRD gives the employer a dedicated epic (Epic 6) and standalone API requirements (FR-8), not just a footnote in the Learner's journey. The separation of wallet-connected and guest-mode experiences (NFR-4.3, FR-1.4) reflects real product shape awareness — many Web3 PRDs ignore the non-crypto-native user entirely.

The 26-week phase plan is ambitious but plausible for a team with existing codebase, given that: (a) the React/Vite app already exists, (b) the lesson content exists, (c) the ZK work is isolated to Phase 3. The risk is Phase 4 (300+ scenarios authored by Fayah — OQ-3) creating a content production bottleneck that Phase 5 and 6 depend on. This is flagged as an open question but not as a schedule risk. For a launch-stage product, this deserves a risk flag.

The consumer UX shape (play-to-earn, game engine, leaderboard) is consistent with the target age range and the moral education mission. The educator portal as a DAO-mediated content marketplace is a coherent mechanism that differentiates MVFN from both traditional EdTech and generic P2E platforms.

### Findings

- **medium** Content production risk for Phase 4 not flagged as schedule risk (§8 Phase 4, OQ-3) — The 300+ scenario library is a Phase 4 dependency, authored by Fayah (one person), with no community pipeline until Phase 5. If content is not ready, Phase 4 cannot deliver its exit criteria. *Fix:* Add a risk note in Phase 4: "[RISK: Content bottleneck — 300 scenarios authored by single contributor. Mitigation: begin scenario authoring in Phase 2; community beta authoring via Educator Portal before Phase 5 launch.]"
- **low** No explicit mention of existing learner migration UX (OQ-8 vs. §8 Phase 2) — OQ-8 asks about localStorage migration but Phase 2 exit criteria does not reference it. If early adopters cannot have their progress migrated, they churn at launch. *Fix:* Add to Phase 2 exit criteria: "Existing localStorage progress import flow tested for 20 representative accounts."

---

## Mechanical notes

- **Glossary consistency:** All primary acronyms in §4–§6 (MRL, MAS, CourseNFT, ZK-Proof, GameVault, DAO, IPFS, PoH, ENS) appear in §13. No drift detected. "Completion Oracle" (mentioned in Phase 2 task table) is not in the glossary and is not defined elsewhere — add it.
- **ID continuity:** FR-1.1 to FR-10.4 — contiguous, no gaps. NFR-1.1 to NFR-5.3 — contiguous, no gaps. Epic stories have no IDs, which will cause cross-reference issues when stories are broken out into individual story files. Recommend adding E1-S1, E1-S2, etc.
- **Cross-reference roundtrip:** OQ-4 (PoH provider) is referenced correctly against Phase 3. OQ-2 (supply) referenced against Phase 2. OQ-5 (DAO quorum) should be Phase 3 or 4 given the Governor contract is designed in architecture before Phase 5. Deadline needs moving.
- **FR-4 / §9 consistency:** FR-2.7 says 10% burn on "all MRL spent." §9 Spend Table confirms 10% burn for all items except educator fee which says "10% burned or to treasury." This is the inconsistency flagged in Done-ness. The Earn Table is internally consistent.
- **FR-5.3 / §9 MAS table:** Multiplier breakpoints are identical in both locations (0–33 = 1.0x, 34–66 = 1.5x, 67–100 = 2.0x). No drift.
- **Phase plan vs. FR mapping:** FR-9 (Identity / Sybil Resistance) is implemented in Phase 7, but FR-9.1 (PoH) directly affects FR-1.5 (one wallet = one account) which is a Phase 1 MUST. If PoH is not available until Phase 7, the Phase 1 "one wallet per account" enforcement relies solely on server-side logic (not PoH). This needs a bridging note in Phase 1.
- **"MVFN-Intellusia DAO"** — the name appears in §1 but "Intellusia" does not appear in the glossary, is not explained, and does not recur. Either define it or remove it.
- **Table formatting:** The "Why Blockchain" table in §2 is missing its header row separator (the `| --- |` row). This will render incorrectly in most Markdown parsers. Fix the table formatting.

---

*Review conducted against BMAD-Method PRD rubric — launch-stage, chain-top, brownfield, multi-stakeholder B2B + consumer product.*  
*Reviewer: Claude Code (claude-sonnet-4-6) — 2026-05-25*
