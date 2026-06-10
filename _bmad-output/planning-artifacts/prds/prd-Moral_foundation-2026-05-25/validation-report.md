# Validation Report — MVFN App → dApp Transformation

- **PRD:** `docs/PRD.md`
- **Rubric:** `.claude/skills/bmad-prd/assets/prd-validation-checklist.md`
- **Run at:** 2026-05-25T00:00:00Z
- **Grade:** Poor

## Overall verdict

The PRD is structurally mature and unusually honest for a launch-stage Web3 product: it names real open questions, distinguishes MUST from SHOULD rigorously, and gives downstream agents (UX, architect, story writer) enough signal to start work. However, three areas carry genuine delivery risk: the token economy is missing its most critical number (total genesis supply), the ZK-proof system has a technical incoherence that could invalidate FR-4 as written, and the DAO cold-start problem is unresolved in a way that will block Phase 5 exit. Fixing these three items upgrades the PRD from "ready for architect review with caveats" to genuinely launch-ready.

The grade is **Poor** due to one critical finding (ZK-proof technical incoherence) — the underlying PRD quality is high and would reach **Good** or **Excellent** with the three blocking items resolved.

## Dimension verdicts

- Decision-readiness — adequate
- Substance over theater — adequate
- Strategic coherence — strong
- Done-ness clarity — adequate
- Scope honesty — strong
- Downstream usability — adequate
- Shape fit — strong

## Findings by severity

### Critical (1)

**[Done-ness clarity]** — ZK-proof mechanism technically incoherent as specified (§ FR-4.1–4.4)
Per-wallet randomized question selection + client-side ZK-proof + on-chain verification is architecturally underspecified. The verification key derivation, trusted setup, and answer-set commitment scheme are not described. An engineer cannot implement this without resolving the circuit design first.
Fix: Add an `[ARCHITECTURE NOTE]` in FR-4: "ZK circuit design TBD in Phase 3 spike; options: (a) commit-reveal with hash-based proof, (b) single universal circuit with answer commitments embedded at content load time. Architect decision required before Phase 3 kickoff."

### High (5)

**[Decision-readiness]** — Missing genesis supply brackets (§ 9, OQ-2)
The token economy spec defines rates, multipliers, burn percentages, and a halving schedule without anchoring to a total supply. Downstream tokenomics modelling, smart contract minting cap, and treasury sizing are all blocked.
Fix: Add a working assumption bracket (e.g., "Working assumption: 100M–500M MRL; final number resolved by Phase 2 kickoff — see OQ-2") directly in §9.

**[Decision-readiness]** — DAO cold-start unresolved at architectural decision point (§ 7, FR-6, OQ-5)
The OpenZeppelin Governor contract requires knowing whether founding governance uses a multisig override, a genesis token distribution, or a timelock before the community accrues voting weight. OQ-5 is flagged for Phase 5 kickoff — by then the architecture is already drafted.
Fix: Add a `[ASSUMPTION]` to FR-6: "Founding governance: a 3-of-5 multisig holds temporary veto power until 1,000 unique wallets have voted. Final model to be confirmed OQ-5."

**[Substance over theater]** — Personas lack protagonist texture for UX sourcing (§ 3)
No named protagonists, no behavioral scenario, no failure mode differentiation across the 14–100 age range. A UX designer cannot produce a journey map from "all people (14–100)."
Fix: Add 2–3 named protagonist micro-profiles (e.g., "Amara, 17, Kingston — mobile-only, no prior crypto wallet; Marcus, 34, Toronto — HR manager querying B2B API").

**[Done-ness clarity]** — Voting cost mechanic missing from FR-6, present only in Epic 4 and §9 (§ Epic 4, FR-6, §9)
"Spend 50 MRL to vote" is a significant governance design decision (pay-to-play dynamic + burn pressure) but does not appear in FR-6. The DAO contract depends on whether voting locks, burns, or requires a balance threshold.
Fix: Add FR-6.7: "Casting a vote requires spending 50 MRL (burned); voting power within that spend is proportional to total MRL held."

**[Downstream usability]** — External architecture reference is likely a dead link (§ 7)
`mvfn_architecture.md` is referenced as if it exists. For a v1.0 PRD this reference is premature.
Fix: Change to: "Full architecture detail will live in `mvfn_architecture.md` — to be created by Architect in Phase 1. This section provides the binding constraints for that document."

**[Done-ness clarity]** — FR-7.2 "burned or sent to treasury" is ambiguous (§ 4, FR-7.2)
The burn rate model in §9 requires consistency. "Or" makes the educator fee disposition nondeterministic.
Fix: Decide and state: "Educator fee: 10% burned (consistent with FR-2.7); 90% to treasury."

### Medium (9)

**[Decision-readiness]** — B2B pricing decision deferred too late (§ FR-8.1, OQ-7)
The API is built in Phase 6 but the pricing model is not decided until Phase 6 kickoff. Auth mechanism and metering affect contract design and off-chain billing infrastructure.
Fix: Move OQ-7 deadline to Phase 3 kickoff; add a working assumption.

**[Substance over theater]** — NFR-3.1 concurrency target unverifiable as written (§ 5, NFR-3.1)
"Architecture supports 100,000+ concurrent learners" has no attached test method, no bottleneck identification, no service boundary.
Fix: Add a verification note naming the load test approach.

**[Strategic coherence]** — Revenue goal has no metric in §11 (§ Goal 4 vs. §11)
Sustainable revenue is a stated strategic goal but no revenue target appears in launch metrics.
Fix: Add a revenue metric row to §11.

**[Strategic coherence]** — MAS gaming attack has no counter-metric (§ FR-5, §11)
A learner can systematically probe scenario choices to maximize MAS and MRL yield. No detection threshold is specified.
Fix: Add a health indicator for MAS inflation anomaly.

**[Done-ness clarity]** — FR-9.1 references a decided PoH provider when OQ-4 is open (§ FR-9.1, OQ-4)
Fix: Change FR-9.1 to reference the provider as TBD: OQ-4.

**[Done-ness clarity]** — Time-lock minimum duration not specified (§ FR-4.5)
"Minimum session duration" has no value.
Fix: Specify duration per lesson tier (Foundation / Applied / Advanced).

**[Scope honesty]** — No inline `[ASSUMPTION]` tags in FR text (§ 4 generally)
Critical assumptions at FR-7.2, FR-9.1, FR-6.2, FR-2.8 are not flagged at source.
Fix: Add `[ASSUMPTION: see OQ-X]` inline tags at the relevant FRs.

**[Downstream usability]** — Epic acceptance criteria inconsistently self-contained (§ 6, Epics 3–7)
Story writers extracting Epics 3–7 must cross-reference §4 for complete behavior.
Fix: Add a "Source FR" column or inline the missing specifics per story.

**[Downstream usability]** — MAS delta authoring and governance not specified (§ FR-5.2, FR-5.7, FR-10.2)
Who authors MAS delta values? Who can change them post-launch?
Fix: Add FR-5.8: "MAS delta values authored by MVFN team at launch; changes require DAO vote (FR-6.4)."

**[Shape fit]** — Content production risk for Phase 4 not flagged as schedule risk (§ 8 Phase 4, OQ-3)
300+ scenarios authored by one person (Fayah) with no community pipeline until Phase 5.
Fix: Add a risk note in Phase 4 with mitigation: begin scenario authoring in Phase 2.

### Low (8)

**[Decision-readiness]** — Chain fallback has no consequence mapping (§ OQ-1, §7)
Fix: Add one sentence on what triggers a fallback and confirming contract portability.

**[Substance over theater]** — NFR-4.4 WCAG 2.1 AA is a declaration, not a requirement (§ 5)
Fix: Add testing methodology (axe-core CI scan + manual screen-reader test).

**[Done-ness clarity]** — Cooldown period duration not specified (§ FR-4.7)
Fix: "Cooldown: 24 hours per lesson per wallet (enforced by GameVault)."

**[Scope honesty]** — Phase 8 (post-mainnet iteration) absent (§ 8)
Fix: Note "post-launch iteration governed by DAO" in §8 or §10.

**[Downstream usability]** — "Livity" and "Overstanding" defined but not operationalized (§ 13 vs. §4–6)
Fix: Either reference in §1 or move to a cultural/brand document.

**[Downstream usability]** — FR table columns inconsistent across NFR sections (§ 4)
NFR-2 through NFR-5 drop the Priority column.
Fix: Add a note that all NFRs are MUST unless marked SHOULD.

**[Shape fit]** — No explicit mention of existing learner migration UX (§ OQ-8, Phase 2)
Fix: Add to Phase 2 exit criteria: "Existing localStorage progress import flow tested."

**[Mechanical]** — Multiple mechanical issues (see Mechanical notes)

## Mechanical notes

- "Completion Oracle" (§8 Phase 2 task table) is not in the Glossary — add it.
- Epic stories have no IDs — recommend E1-S1, E1-S2 etc. for downstream story files.
- OQ-5 deadline should move to Phase 3 or 4; DAO Governor architecture must be designed before Phase 5.
- "MVFN-Intellusia DAO" — "Intellusia" appears once in §1, is not defined in §13, and does not recur — define or remove.
- Phase 1 "one wallet per account" (FR-1.5) relies on server-side enforcement because PoH (FR-9.1) is not integrated until Phase 7; needs a bridging note in Phase 1.
- "Why Blockchain" table in §2 is missing its Markdown header separator row — will render incorrectly in most parsers.
- FR-5.3 / §9 multiplier breakpoints are consistent (no drift).
- All primary glossary terms (MRL, MAS, CourseNFT, ZK-Proof, GameVault, DAO, IPFS, ENS) resolve correctly — no drift detected.

## Reviewer files

- `review-rubric.md`
