# PROVISIONAL
### Game Design Document · v0.2 (Expanded: Realism, Toolkit, Pacing, Endings)

> *Every stamp is a story. Every rule has an author.*

**Working title:** Provisional
**Genre blend:** Bureaucratic puzzle · Roguelike deckbuilder · Asymmetric PvP · Career sim · Narrative drama
**Platform:** PC first (Steam), tablet/Switch port later
**Rating target:** Mature (authoritarian themes, detention, family separation, non-graphic)
**Players:** Single-player campaign, roguelike mode, 1v1 online

---

## Contents
1. Vision
2. Design Pillars
3. Audience and Comparables
4. Game Modes Overview
5. World and Setting
6. Story: The Career of an Inspector
7. Career System
8. Shift Structure
9. Core Loop: The Desk
10. The Regulation Deck (Roguelike Layer)
11. Consequence Ledger and Factions
12. Home Life and Economy
13. Management Layer
14. Multiplayer: The Counter
15. Meta Progression and Cross-Mode Links
16. Campaign Shift-by-Shift Outline
17. Procedural Content and Fairness
18. UX/UI and Accessibility
19. Art and Audio Direction
20. Technical Design
21. Scope, Production Plan, Risks
22. Business and Metrics
23. Real-Life Grounding Layer *(new)*
24. Expanded Desk Toolkit *(new)*
25. Playtime Budget and 8-10 Hour Pacing *(new)*
26. Ending Architecture *(new)*
27. v0.2 Scope and Risk Impact *(new)*
28. Appendices

> **What changed in v0.2**
> - **Closer to real life (§23):** a real procedure model (Manifest, Primary and Secondary inspection, Dispositions, Appeals), human texture, benign anomalies, rights as gameplay, workplace systems, a Disparity Report, and a world-state feed.
> - **Desk Toolkit expanded (§24):** from about 10 tools to **45** (3 core + 42 catalog) with loadouts, costs, Evidence Grades, a proportionality ladder, and maintenance.
> - **Playtime re-budgeted (§25):** campaign cut from 12-14 h to **8-10 h** (median 9.0 h) with a shift-by-shift time table and cut ladder.
> - **Endings rebuilt (§26):** 8 headline endings + 4 early exits + 12 thread outcomes, with **Fork Points** so a normal player can see **3 endings in about 12 hours**.
> - **Edited:** §4, §6.6, §8, §9, §14.6, §16, §17.5.

---

## 1. Vision

### 1.1 High concept
You are a clerk at a border crossing who works their way up a state bureaucracy over five years. Each shift you check documents against a **living rulebook** that changes, stacks, and contradicts itself. Every ruling is recorded in a ledger that comes back to haunt or save you. When you want a different challenge, you can sit on the other side of the desk and try to **fool a real human inspector**.

### 1.2 Why a genre mix
The original formula (check documents, obey rules, feel guilty) is brilliant but **solved once learned**, scripted on both sides of the desk, and flat in progression. Each added genre fixes one of those weaknesses and keeps the same emotional engine.

| Genre | What it adds | Weakness of the classic formula it fixes |
|---|---|---|
| Bureaucratic puzzle (core) | Rule-checking under time pressure | Foundation, kept intact |
| Roguelike deckbuilder | Regulations as cards that draft, stack, expire, conflict | Rules get memorised and the game is solved |
| Asymmetric PvP | A human forger vs a human inspector | The opposition is a script |
| Career sim / management | Ranks, branches, a section to run | Progression is just "next day" |
| Narrative drama | Five-year arc, recurring cast, 24 endings and outcomes | Story is thin between shifts |
| Detective / deduction | Cross-referencing, testimony, truth model | Checking is mechanical, not inferential |
| Household survival | Rent, heat, medicine, a child to raise | Kept as the moral squeeze |

### 1.3 Player fantasy
"I am a small person inside a big machine. I can follow it, bend it, or break it, and I will be remembered for which."

### 1.4 Elevator pitch
*Papers, Please meets Slay the Spire meets a long career in a ministry that keeps rewriting its own laws. Climb the ranks, shape the rulebook, and when you're done being the inspector, go forge your way past someone else.*

---

## 2. Design Pillars

| # | Pillar | In practice | Design test |
|---|---|---|---|
| 1 | **The rulebook is alive** | Directives shuffle, stack, expire, and contradict. No two careers share a rule set. | Can a veteran still be surprised in Year 5? |
| 2 | **Every ruling has a face** | Decisions are logged and return as people, news, and consequences. | Can the player recall a specific applicant by name? |
| 3 | **Fairness over gotchas** | Every correct ruling is deducible from information on screen. | Can the debrief show the exact clue the player missed? |
| 4 | **Both sides of the desk** | Playing the forger teaches you to inspect, and vice versa. | Do PvP lessons change how people play the campaign? |
| 5 | **A career, not a job** | Rank changes verbs, not just numbers. | Does each Year add a new way to play, not just harder queues? |
| 6 | **Dread with a pulse** | Dry bureaucratic humour, small kindnesses, and warmth balance the bleakness. | Does each shift include at least one human moment? |

---

## 3. Audience and Comparables

**Primary:** Fans of narrative-puzzle and "moral burden" games (ages 18-40) who want replayability. **Secondary:** Roguelike/deckbuilder players who like systems mastery; competitive players who like bluffing and deduction.

**Comparables:** *Papers, Please* (core fantasy), *Return of the Obra Dinn* (deduction), *Slay the Spire* (draft and synergy loop), *Inscryption* (genre-blending with meta-narrative), *Beholder* (state-sanctioned moral pressure with household stakes), *Not Tonight* (gatekeeping as satire).

**Differentiator:** the only game where the rulebook is a deck, the career is a ladder with branches, and the opposition is another player.

---

## 4. Game Modes Overview

| Mode | Summary | Session length | Priority |
|---|---|---|---|
| **The Career** (campaign) | 5 Years, 32 key shifts, authored story, 8 headline endings + 4 early exits + 12 thread outcomes | 12-22 min per shift (including Home and Debrief), **8-10 hr total** | P0 |
| **Directive Mode** (roguelike) | Endless run. Draft a Directive each shift, survive as long as possible | 60-90 min per run | P0 |
| **The Counter** (PvP) | 1v1 asymmetric: Inspector vs Applicant, roles swap | 15-20 min per match | P0 |
| **Dossier by Post** (async PvP) | Build a case on your own time, others inspect later | 5 min per action | P1 |
| **Two-Booth Relay** (co-op) | Two inspectors, split documents, radio only | 20 min | P2 |
| **Records Annex** (archive) | Browse your own ledger, endings, cast, stats | Open-ended | P1 |

All modes share one **Desk engine**, one **Rule engine**, and one **Document generator**. PvP is the same game with a human providing the case instead of the generator.

---

## 5. World and Setting

### 5.1 Setting
**Era:** Fictional mid-century analog world (the "Concord Year 41"). Typewriters, pneumatic tubes, rotary phones, punch-card Records, grainy monitors in the Annex. No smartphones, no biometrics beyond fingerprints and photographs.

**Nations**
- **The Halvane Commonwealth** (your country): a tired republic hardening into a security state.
- **The Dominion of Torrek** (across the river): industrial, rigid, and the reason for the tension.
- **The Free Cantons** (by rail): trade-minded, loosely governed, the source of most smuggling and most hope.

**Location:** **Kessel Bridge Crossing**, "the Gate": a river bridge plus a rail platform, with a customs shed, holding rooms, a Records Annex, and 12 inspection booths.

**Framing device:** The **Kessel Accord**, the treaty that keeps the Gate open, expires at the end of Year 5. Everyone knows. Nobody knows what replaces it.

### 5.2 Institutions
| Institution | Role |
|---|---|
| **Ministry of Passage** | Your employer. Issues Directives. Face: Director Ysolde Marrow |
| **Bureau of Internal Review** | Audits inspectors. Polite, relentless |
| **Guild of Clerks** | Union. Protects staff, bargains over quotas |
| **Chamber of Commerce** | Merchants who want smooth lanes and will pay for them |
| **Lantern Network** | Underground that moves people and records. Leaves signs: a lantern doodle on documents |

### 5.3 Tone
Quiet dread, dry humour, small kindnesses. The state is not cartoonishly evil; each rule has a reason that sounds plausible when it is first read aloud.

---

## 6. Story: The Career of an Inspector

### 6.1 Premise
Your younger brother **Tobin** crossed the Gate two years ago and never arrived. Records say he was "processed." You take a clerk job at the Gate to find out how. You raise his daughter **Pell** (9) and care for your mother **Ines** (ill, needs medicine and heat).

### 6.2 Protagonist
Customisable name and pronouns, fixed backstory. Default surname **Vale**. The protagonist is mostly a **mute stamp-holder**; personality emerges through choices, not dialogue.

### 6.3 Cast
| Character | Role | Secret / Arc |
|---|---|---|
| **Chief Corvin Haske** | Booth chief, gruff mentor | Signed Tobin's file under orders. **Secretly the Lamplighter**; revealed in Year 4 |
| **Inspector Dalia Orne** | Peer, Guild steward, sarcastic | Rival or ally depending on how you treat her. Humour relief |
| **Auditor Seren Moss** | Bureau of Internal Review | Foil. Can become an ally if your ledger is clean (or convincingly explained) |
| **Director Ysolde Marrow** | Ministry head | Believes the Directives prevent war with Torrek. Reasonable, and wrong in ways that matter |
| **Mirela Dace** | Courier, recurring applicant | Carries messages for the Lantern Network. Your first recruiter |
| **Old Ferenc** | Daily commuter, cobbler | The emotional anchor. A recurring "easy" applicant whose paperwork slowly breaks |
| **Pell** | Niece | Her questions and drawings reflect your choices |
| **Ines** | Mother | Health is the household clock |
| **Tobin** | The missing brother | Alive. Carries evidence of the Resettlement Register across the river |

### 6.4 The central mystery: Directive Zero
A quiet rule called **Directive Zero** routes applicants stamped *Detain-R* to **Annex 4**. Nobody returns. It is never in your Binder. You discover it only by noticing patterns in your own ledger and cross-referencing the Records Annex.

### 6.5 Five-Year structure
| Year | Rank | Theme | Beat |
|---|---|---|---|
| **1. Probation** | Probationary Clerk | Learn the rules, obey | Hook: a letter mentioning Tobin. First coded lantern note |
| **2. The Inspector** | Inspector | Discretion and temptation | Gray rules appear. Chamber, Lantern, and Guild begin courting you |
| **3. The Tightening** | Senior Inspector | Rules multiply and conflict | The Flood crisis. Secret directives. Choose a career branch |
| **4. The Floor** | Section Chief | Responsibility for others | Management. Annex infiltration. Haske's confession |
| **5. The Gate** | Director candidate | Reckoning | The Accord ends. Your ledger goes on trial. Final signing |

### 6.6 Headline endings (8)
| # | Ending | Core conditions (simplified) |
|---|---|---|
| 1 | **The Faithful Director** | Ministry standing high, Order dominant, sign closure |
| 2 | **The Quiet Reformer** | Balanced standings, rewrite Directives from within. Modest and hopeful |
| 3 | **The Lantern Keeper** | Lantern standing max, help the final exodus, leave your post |
| 4 | **The Open Gate** | Truth + Mercy high, publish the ledger. Uprising, high cost |
| 5 | **The Hollow Director** | Profit + Chamber dominant. You win, and it shows |
| 6 | **The Reckoning** | Fail the Year 5 audit. Exile or prison, with a final scene for Pell |
| 7 | **The Last Clerk** *(hidden)* | Never use a Waiver or a Gray Rule override. The Gate runs forever. Bleak satire |
| 8 | **Tobin's Return** *(secret)* | Specific flags from Years 2-4 plus Pell's trust. He crosses on the final night |

*These are the **headline** endings. The full ending system (4 early exits, 12 thread outcomes, Doors, and Fork Points for replay) is in §26.*

### 6.7 Narrative design rules
- Story is told **through documents**: marginalia, stamps, crossed-out lines, lantern doodles.
- No shift is "just a tutorial"; each has a story beat and a human moment.
- **Recurring characters have a decay or recovery arc** driven by your rulings (e.g. Ferenc's paperwork gets worse as the rules tighten).
- Players can finish without discovering everything. The Records Annex rewards curiosity, never gatekeeps the ending.
- Content warnings and a "skip graphic scene" option for heavy beats.

---

## 7. Career System

### 7.1 Rank ladder
| Rank | Year | New verbs | New constraints |
|---|---|---|---|
| **Probationary Clerk** | 1 | Admit, Deny, Detain. 3 document types. Rulebook basics | No discretion. One strike and a warning |
| **Inspector** | 2 | Interrogate (3 questions), Waivers (limited exceptions), UV lamp | Quotas introduced. Gray Rules appear |
| **Senior Inspector** | 3 | Interpret Gray Rules, mentor trainees, cross-reference Annex | Higher stakes. Binder grows |
| **Section Chief** | 4 | Run a section (3-5 booths), budget, hire/fire, Referral Desk | Accountable for staff errors |
| **Director Candidate** | 5 | Sign or repeal Directives, appear before Review | Your whole ledger is evidence |

### 7.2 Career branches (Year 3 fork)
| Branch | Gameplay shift | Priority |
|---|---|---|
| **Line Track** (default) | Section Chief: management plus a priority lane | P0 |
| **Union Track** | Guild Steward: negotiate quotas, defend inspectors, strike mini-game | P1 |
| **Review Track** | Auditor: audit other inspectors' ledgers (deduction mode), expose or protect | P2 |

All three converge on the Year 5 audit, but you enter it with different allies and different evidence.

### 7.3 Promotion mechanics
- Promotion is gated by a **Review Score** (accuracy, efficiency, faction standing) and a **narrative key** (e.g. a specific shift outcome).
- You can **decline** a promotion once (e.g. to stay with Ferenc's booth), at a cost to income and access.
- Demotion is possible after major failures (loss of tools, pay cut).

### 7.4 Wages and benefits
Base salary by rank, plus bonus per correct ruling, minus citations. Benefits unlock by rank: heating allowance, medicine subsidy, school stipend. These make promotion an economic lifeline, not just a trophy.

---

## 8. Shift Structure

### 8.1 Anatomy of a shift
| Phase | Duration | What happens |
|---|---|---|
| **1. Commute / Morning** | 30-45 s | Short vignette at home or on the walk. Sets mood. Small choices |
| **2. Roll Call, Briefing, Manifest** | 1-1.5 min | Chief reads new Directives. Bulletins. The Manifest. Pick your tool loadout and Waiver tokens |
| **3a. Queue, Part 1** | 3-5 min | Core gameplay |
| **3b. Break Room** | 30-60 s (optional) | Coffee, rumours, a human beat. Restores Composure |
| **3c. Queue, Part 2** | 3-5 min | Core gameplay, usually with the shift's twist |
| **4. Closing Bell and Handover Log** | 30-45 s | Tally of rulings, wages, citations. Notes for the next shift |
| **5. Debrief** | 1-1.5 min | "Ripple Report": consequences, faction changes, a review of one missed clue |
| **6. Home Phase** | 1.5-3 min | Pay bills, family scenes, night events, optional piecework |

**Total: 12-22 minutes per shift** (Queue 5-10 min). The full time budget is in §25.

### 8.2 Shift types
| Type | Description |
|---|---|
| **Standard** | Normal queue |
| **Surge** | Bigger queue, shorter patience. Triage matters |
| **Skeleton Crew** | Fewer booths. Referrals stack |
| **Lockdown** | Border restricted. Strict Directives. Tension high |
| **Audit Day** | Bureau observes. Accuracy is scored harshly |
| **Night Shift** | Fatigue effects, limited lighting, odd applicants |
| **Ceremony** | State visit. Perfection demanded, hidden security rules |
| **Crisis** | Story event (flood, riot, coup). Rules suspended or rewritten live |

### 8.3 Time and flow
- **Shift clock:** displayed as a wall clock. Each applicant has a **patience bar**.
- **Queue pressure:** a visual line outside the window. If it grows too large, penalties trigger (angry crowd, supervisor visits).
- **Pause:** allowed between applicants only (a stamp can be held).
- **Pacing rule:** every shift has a rhythm: easy, easy, puzzle, human, puzzle, surge, human, final twist.
- **Mid-shift Break:** the queue pauses at the halfway point so the player can reset Composure or skip straight to Part 2. The Break Room is optional and never blocks progress.

---

## 9. Core Loop: The Desk

### 9.1 Per-applicant loop
1. **Greet:** applicant arrives, patience bar starts.
2. **Request documents:** applicant slides documents across the counter.
3. **Inspect:** compare fields across documents and against the Binder.
4. **Investigate (optional, costs time):** interrogate, scan luggage, cross-reference Records, call the supervisor.
5. **Rule:** Admit, Deny (with reason code), Detain, Refer, or Waive.
6. **Stamp and annotate:** stamp the passport, optionally add a margin note.
7. **Aftermath:** immediate reaction, possible citation, queue advances.

### 9.2 Rulings
| Ruling | Effect | Risks |
|---|---|---|
| **Admit** | Applicant passes | Wrongly admitting a violator = citation |
| **Deny** | Applicant turned back, with a reason code | Wrongly denying = citation and Mercy/Truth ripples |
| **Detain** | Applicant to Holding for review | Limited by Holding capacity. Overuse alerts the Bureau |
| **Refer** | Pass to supervisor (slow, safe, but costs time) | Frequent referrals hurt efficiency |
| **Waive** | Spend a Waiver token to override one rule | Tokens are scarce and logged |

*Extended dispositions (Seize, Secondary, Admit with Conditions, Defer, Refer out) unlock across Years 2-4. See §23.2.*

### 9.3 Desk tools (core set; the full 45-tool catalog is in §24)
| Tool | Unlock | Use |
|---|---|---|
| **Rulebook (Binder)** | Y1 | Tabbed, pin up to 3 rules to the desk edge |
| **Magnifier** | Y1 | Zoom documents for fine print and seals |
| **Stamp set** | Y1 | Admit / Deny / Detain / custom |
| **Interrogation** | Y2 | 3 question slots per applicant (Purpose, Sponsor, Origin knowledge, Luggage, custom) |
| **UV Lamp** | Y2 | Reveals watermark and ink anomalies |
| **Scale and Measure** | Y2 | Height/weight/luggage checks |
| **Records Terminal** | Y3 | Cross-reference watchlists, previous crossings, your own ledger |
| **Fingerprint pad** | Y3 | Compare prints |
| **Radiophone** | Y3 | Ask Customs/Health/Bureau |
| **X-ray cabinet** | Y4 | Contraband inside luggage |

### 9.4 Interrogation
- Every applicant has a **Truth Model** (see §17). Answers are generated from it.
- **Tells:** hesitation, contradictions, details that don't match documents. Tells are visible but ambiguous: not all liars squirm, not all squirmers lie.
- **Composure** (your focus meter): hard interrogations drain it. Low composure makes the Magnifier jitter, the UI blur slightly, and your stamp slower. Break, coffee, and good news restore it.
- Applicants can **plead, bribe, threaten, appeal, or confess**. The reaction depends on their honesty profile.

### 9.5 Discrepancy taxonomy (the clue vocabulary)
| Category | Examples |
|---|---|
| Data mismatch | Name, DOB, address differ between documents |
| Expiry | Expired passport or permit |
| Forged mark | Wrong seal, ink variance, off-center stamp |
| Missing document | Required slip not provided |
| Testimony conflict | Answer contradicts document |
| Contraband | Banned item in luggage |
| Behavioural tell | Nervous, rehearsed, or oddly calm |
| Cross-reference | Watchlist or earlier record conflicts |
| **Rule conflict** | Two Directives disagree on this applicant (Gray Rule) |

### 9.6 Penalty model
- **Warning** (first N per Year, free), then **Citation** (wage deduction), then **Formal Notice** (affects promotion), then **Review** (Bureau hearing).
- Citations are issued **live** for blatant errors and **delayed** (next shift) for subtle ones. Both are always explained in the Debrief.

---

## 10. The Regulation Deck (Roguelike Layer)

The rulebook is a **deck of Directive cards**. This is the central innovation.

### 10.1 Card anatomy
| Field | Purpose | Example |
|---|---|---|
| **Name** | Memorable handle | "Southern Rail Embargo" |
| **Type** | Document / Origin / Biometric / Contraband / Quota / Exemption / Procedural / Emergency / Secret | Origin |
| **Condition** | When it applies | Applicant arrived by rail from the Free Cantons |
| **Action** | What you must do | Require a Health Slip dated within 3 days |
| **Severity** | Citation level if broken | Minor |
| **Sunset** | Shifts until it expires | 4 |
| **Issuer** | Which faction wrote it | Ministry |
| **Tags** | For synergies and conflicts | `rail`, `health`, `cantons` |

### 10.2 The Binder
- Active Directives live in your **Binder**. Capacity grows by rank: **5 (Y1) to 12 (Y5)**.
- At capacity, new Directives force a **repeal choice**: drop one old rule (it may return later in a different form).
- Directives show a **sunset counter**. Expiry is announced in briefings so veterans can anticipate it.

### 10.3 Drafting
| Context | How Directives arrive |
|---|---|
| **Career, Year 1** | Fixed, tutorial order |
| **Career, Year 2-3** | Ministry issues 1-2 per briefing. You sometimes choose 1 of 2 (Chief's recommendation vs. Guild's) |
| **Career, Year 4-5** | You *propose* Directives to the Ministry and shape their wording via sliders (strictness, scope, sunset) |
| **Directive Mode** | Draft 1 of 3 "Ministry Memos" each shift. Cards come with a risk/reward tag |

### 10.4 Gray Rules (conflicts)
Two active Directives can give different required rulings for the same applicant. Example: *"Admit all medical couriers"* vs. *"Deny anyone from the Free Cantons without a Health Slip."*
- The game raises a **Conflict Stamp**: you must choose an **Interpretation**.
- Each choice shifts faction standing and may trigger citations from the other issuer.
- A resolution hierarchy (Emergency > Procedural > Standard) exists, but **Chiefs can override it by policy** in Year 4+.
- Conflicts are always **deducible**: the Binder highlights the clashing cards when you tap the applicant's record.

### 10.5 Doctrines (set bonuses)
Collecting tag combos activates **Doctrines**: bonuses with moral costs.

| Doctrine | Trigger | Benefit | Cost |
|---|---|---|---|
| **Closed Border** | 3+ Origin-restrict cards | +10% wage, fewer smuggling checks | Mercy drain, refugees get turned away |
| **Open Commerce** | 3+ Exemption cards for merchants | Chamber standing, faster queues | Bureau suspicion, contraband risk |
| **Paper Shield** | 3+ Procedural cards | Fewer citations | Lower efficiency |
| **Quiet Hand** | 2+ Secret cards | Unlocks hidden verbs | Truth cost if discovered |

### 10.6 Secret Directives
Some cards are **never shown in the Binder**. They appear as odd outcomes (e.g. *Detain-R always sends people to Annex 4*). The player pieces them together from ledger evidence and the Records Annex. **Directive Zero** is the central one.

### 10.7 Anti-solve design
- Rule parameters mutate between runs (thresholds, dates, origins).
- Sunsets mean knowledge is perishable.
- Conflicts require judgment, not memorisation.
- The generator chooses discrepancies relevant to **current active cards**, so every shift tests the current deck.

### 10.8 Sample Directives
| Name | Type | Condition | Action | Sunset |
|---|---|---|---|---|
| Rail Embargo | Origin | From Free Cantons by rail | Require Health Slip (≤3 days) | 4 |
| Sponsor Verification | Document | Work Docket present | Sponsor letter must match docket employer | 6 |
| Medical Priority | Exemption | Carries Medical Courier badge | Admit without queue wait | 3 |
| Seed Ban | Contraband | Any luggage | Deny if loose seeds found | 8 |
| Night Curfew | Procedural | Arrival after 20:00 | Detain unless pre-cleared | 2 |
| Surge Quota | Quota | Surge shifts | Process at least 22 applicants | 1 |
| Torrek Courtesy | Emergency | State visit | Admit delegation, no inspection | 1 |
| Press Hold | Procedural | Press badge | Refer to supervisor | 5 |
| Family Reunification | Exemption | Sponsor is first-degree kin | Waive Entry Writ | 7 |
| Directive Zero | Secret | Detain-R stamped | Route to Annex 4 | ∞ |

---

## 11. Consequence Ledger and Factions

### 11.1 The Ledger
Every ruling is stored as a record:
`applicant_id, shift, rule_ids, ruling, correct?, tags[order, mercy, profit, truth], notes`

### 11.2 Four moral axes (hidden)
The game never says "good" or "evil." It tracks four axes and shows them only through the **Record** the Bureau keeps and the **Annex** you can read later.

| Axis | Raised by |
|---|---|
| **Order** | Strict adherence, detaining suspects |
| **Mercy** | Waivers, protecting applicants, bending rules for need |
| **Profit** | Bribes, Chamber favours, quotas met |
| **Truth** | Accurate rulings, reporting wrongdoing, leaking records |

### 11.3 Ripples
| Type | Delay | Example |
|---|---|---|
| **Immediate** | 0 | Applicant begs, curses, or thanks you |
| **Next shift** | 1 | Bulletin changes, colleague comments |
| **Delayed** | 3-10 | A denied courier is found at the river. A detained applicant's sister arrives |
| **Structural** | 5-15 | New Directive in response to your rulings. Faction event |

### 11.4 Factions
| Faction | Wants | Gives | Punishes |
|---|---|---|---|
| **Ministry** | Order, accuracy | Promotions, Directive input | Citations, Review |
| **Guild of Clerks** | Fair quotas, safety | Backing in audits, tip-offs | Cold shoulder, strikes |
| **Chamber** | Throughput, exemptions | Money, equipment | Leaks, pressure |
| **Lantern Network** | Passage for the vulnerable | Information, safe houses | Withholds help, may expose you |

**Standing** is −3 to +3. Thresholds unlock scenes, tools, and endings. Pleasing everyone is impossible by design.

### 11.5 Example ripple chain
1. Y1 S4: Ferenc's permit is one day expired. You deny him.
2. Y1 S5: His cobbler stall closes. Pell mentions the shoes she needed.
3. Y2 S9: A new rule makes his paperwork impossible. Do you waive?
4. Y3 S18: A journalist's story about "the cobbler who couldn't cross" cites your name.
5. Y5 S29: Ferenc testifies at your hearing, either for or against you.

### 11.6 Debrief clarity
Every Debrief includes **"Why?"**: the exact clue missed or the exact rule that conflicted. This protects Pillar 3 (fairness).

---

## 12. Home Life and Economy

### 12.1 Household
- **Ines** (mother): health decays without medicine and heat.
- **Pell** (niece): hope and trust; her drawings reflect your choices.
- **You:** fatigue, composure.

### 12.2 Pay Period (after each shift)
| Income | Expenses |
|---|---|
| Base wage by rank | Rent |
| Bonus per correct ruling | Heating |
| Overtime (optional) | Food |
| Piecework (forms at home) | Medicine |
| Bribes (Chamber) | School supplies |
| Lantern favours | Optional: radio, gifts, treats |

### 12.3 Pressure model
- Money is **tight but fair**: a careful player can survive on honest wages in Years 1-2.
- Heat spikes in winter. Medicine prices can shift with Ministry decisions.
- **Choices at the kitchen table:** skip dinner, sell the radio, borrow from the Chamber, take piecework (lowers composure next shift).

### 12.4 Failure states
No hard game over in the economy. Instead:
- **Illness** (Ines): reduces her appearances and changes endings.
- **Fatigue** (you): lowers composure.
- **Debt:** Chamber leverage in later Years.
- **Loss of Ines** is possible and handled with care (story consequences, not punishment).

### 12.5 Home scenes
2-3 minute vignettes between shifts. Pell asks about the red stamp. Ines remembers Tobin's old habits. A neighbour asks for a favour. These carry **narrative flags** that gate endings.

---

## 13. Management Layer (Year 4+)

### 13.1 The Floor
As Section Chief you oversee 3-5 booths. Each shift you:
1. **Set Policy:** pick an Interpretation for each active Gray Rule (applies to your staff).
2. **Staff:** assign clerks by trait (Careful, Fast, Soft-hearted, Greedy, Idealist).
3. **Run your own lane:** a lighter queue for high-stakes cases.
4. **Referral Desk:** staff refer tough cases to you as **summary cards**. Decide in seconds.

### 13.2 Staff
| Trait | Effect |
|---|---|
| Careful | Fewer errors, slower |
| Fast | More throughput, more mistakes |
| Soft-hearted | Higher Mercy, more Waivers used |
| Greedy | Chamber bribes, high profit, high risk |
| Idealist | May leak to the Lantern Network |

Staff have arcs, morale, and loyalty. Your backing or abandoning them in audits matters.

### 13.3 Budget
Buy equipment (UV lamps, scales, X-ray), training, bonuses, or hush money. Budget Season (Y4 S23) forces trade-offs between safety, speed, and kindness.

### 13.4 Spot Audits
You audit staff rulings (a light deduction mini-game). Expose, coach, or cover. All three have ripples.

---

## 14. Multiplayer: The Counter

### 14.1 Concept
A human **Applicant** tries to pass through a human **Inspector**. Both play the same Desk engine from opposite sides. Matches swap roles at the halfway point.

### 14.2 Match flow (6 rounds, roles swap after round 3)
| Phase | Duration | Description |
|---|---|---|
| **Brief** | 20 s | Both see **public Directives** (4 cards). Inspector also sees a **Sealed Directive** the Applicant must infer |
| **Workshop** (Applicant) | 3-4 min | Build the case: identity, documents, testimony script, luggage |
| **Inspection** (Inspector) | 90-120 s | Inspect, interrogate, scan, rule |
| **Reveal** | 20 s | Truth is shown: what was forged, what the Inspector missed |
| **Scoring** | 10 s | Points and reputation update |

### 14.3 The Applicant's Workshop
- **Identity template:** pick a base persona (name, origin, purpose).
- **Document Kit:** choose which documents to present. Each can be **Genuine**, **Altered**, or **Forged**.
- **Ink Budget:** forging costs Ink. More Ink = more convincing, but every alteration leaves a **Detectable Trace** (see §14.5).
- **Testimony Script:** pre-write 6 answers to likely questions. The Inspector's questions may force improvisation, which costs **Nerve**.
- **Luggage Grid:** place items. Contraband can be hidden (X-ray and Scale can reveal it).
- **Objective Card:** secret mission (below).

### 14.4 Applicant objectives
| Objective | Win condition |
|---|---|
| **Smuggler** | Pass with contraband |
| **Courier** | Deliver a message or sealed packet |
| **Defector** | Get a person across |
| **Saboteur** | Cause delay or a false detention |
| **Honest** | Pass legitimately. *The Inspector can't know who is honest* |

The **Honest** objective is vital: it punishes paranoid inspectors and lets the Applicant experience being doubted.

### 14.5 Fairness: the Trace System
Every forgery tool leaves a trace of a known type:
- **Ink forgery** → UV variance
- **Seal copying** → edge softness under Magnifier
- **Date alteration** → paper thinning under UV
- **Photo swap** → fingerprint or height mismatch
- **Scripted testimony** → stiffness tells

The Inspector's tools each reveal a specific trace type. **Every forged element is detectable in principle.** Skilled Applicants decide *how many traces to risk.*

### 14.6 Inspector kit
- Same Desk tools as the campaign (see §24), chosen as a **6-tool kit** at match start. The Applicant sees only the Kit Class (§24.10).
- **Detain tokens:** 2 per match. A wrongful detain costs points and shows the Applicant a **Case Note** (humanising the cost).
- Limited time. No chat beyond templated interview questions.

### 14.7 Scoring
| Outcome | Inspector | Applicant |
|---|---|---|
| Correct Admit of Honest | +2 | +2 |
| Correct Deny / Detain of violator | +3 | 0 |
| Violator passes | −2 | +4 (+bonus for objective) |
| Wrongful Detain / Deny of Honest | −3 | +1 (sympathy) |
| Speed bonus | +1 | n/a |

### 14.8 Ladder and seasons
- **Ranks mirror the career:** Clerk to Director. Separate ratings as Inspector and as Applicant.
- **Seasons** (6-8 weeks) rotate the shared Directive pool and add new document types.
- **Rewards:** cosmetics (desk items, stamps, seals), titles, Annex entries.

### 14.9 Other PvP modes
| Mode | Description | Priority |
|---|---|---|
| **Dossier by Post** | Build a case offline. Inspectors review it later (async). Good for mobile/tablet | P1 |
| **Two-Booth Relay** | Two players share a queue, each sees half the documents, radio only | P2 |
| **Sealed Match** | Custom Directive sets, spectator-friendly | P2 |

### 14.10 Safety and integrity
- Server-authoritative. Deterministic rule evaluation.
- Chat limited to **templated memos** (no free text).
- Report and block, matchmaking by rating and behaviour score.
- AI-controlled **ghost applicants** fill queue times (built from past player cases).

---

## 15. Meta Progression and Cross-Mode Links

### 15.1 Seniority (account-wide)
Earned in every mode. Unlocks **content variety, not power**:
- New desk skins, stamp designs, booth decorations
- Additional starting Directive packs for Directive Mode
- Extra Records Annex entries and cast bios
- Alternative opening vignettes for new campaign runs

### 15.2 New Game+ ("Second Posting")
After any ending, restart as a different Inspector at a different post: the Rail Platform, the Customs Shed, or the River Ferry. Same story spine, different applicants, different Directives, new hidden clues.

### 15.3 Directive Mode meta
- Unlock new Directive packs through campaign discoveries.
- Daily challenge seed with a shared leaderboard.
- Ascension-style **Stricter Ministry** levels (fewer Waivers, tighter timers, more conflicts).

### 15.4 Cross-mode synergy
| Link | Description | Priority |
|---|---|---|
| **Ghost Dossiers** | Opt-in: your best PvP forgeries appear as flagged "anonymous applicants" in other players' Crisis shifts | P2 |
| **Lantern Forgers** | Campaign Lantern missions teach forging tools, which unlock the same tools in PvP | P1 |
| **Shared Annex** | One archive for campaign ledger, PvP case notes, and discovered Directives | P1 |

---

## 16. Campaign Shift-by-Shift Outline

*Per-shift time budgets are in §25.3. Major Choices per shift are in §26.8. Tool unlocks are in §24.5.*

### Year 1: Probation (Probationary Clerk)
| # | Shift | Type | Key beat | New mechanic |
|---|---|---|---|---|
| 1 | First Stamp | Standard | Meet Haske. Letter mentioning Tobin arrives with an applicant | Rulebook, Admit/Deny |
| 2 | The Line Gets Longer | Standard | First citation. First Home phase | Health Slip, citations, Home loop |
| 3 | Rainy Tuesday | Standard | First new Directive. Dalia introduced | Directives and sunsets |
| 4 | Old Ferenc | Standard | Recurring commuter with a tiny error | Emotional anchor, Deny vs. Refer |
| 5 | Lantern in the Margin | Surge | Mirela appears. First lantern doodle | Queue pressure, Detain |
| 6 | Count the Cost | Audit | Moss's first visit | Audit scoring, Debrief "Why?" |
| 7 | Probation Review | Standard | Promotion. First Gray Rule. Tobin's file glimpsed | Conflict Stamp |

### Year 2: The Inspector
| # | Shift | Type | Key beat | New mechanic |
|---|---|---|---|---|
| 8 | A Window of Your Own | Standard | Own booth, interrogation unlocked | Interrogation, Waivers |
| 9 | Two Rules, One Man | Standard | Gray Rule hits an innocent applicant | Interpretation choices, faction standing |
| 10 | Cold Snap | Standard | Heating crisis. Chamber offers help | Piecework, bribes |
| 11 | The Courier's Dilemma | Standard | Mirela returns. Recruit offer | Lantern missions |
| 12 | Quota Week | Surge | Quota Directive. Guild grumbles | Quota pressure |
| 13 | Dalia's Booth | Skeleton Crew | Partner shift. Earlier ripples land | Trust, delayed ripple payoffs |
| 14 | Year-End Review | Audit | Promotion. Detain-R and Annex 4 first noticed | Records Terminal preview |

### Year 3: The Tightening (Senior Inspector)
| # | Shift | Type | Key beat | New mechanic |
|---|---|---|---|---|
| 15 | The Trainee | Standard | Mentor a new clerk, Tomas | Trainees |
| 16 | The Flood | Crisis | Dam failure across the river. Mass crossing | Rules suspended and rewritten live |
| 17 | Sealed Orders | Lockdown | Secret Directive evidence appears | Secret cards, pattern deduction |
| 18 | Press Pass | Standard | Journalists. Ferenc story pays off | Truth axis, leaks |
| 19 | The Lamplighter Speaks | Night Shift | Contact with the Network. Choose a side or stall | Lantern gating, fatigue |
| 20 | Fever Night | Night Shift | Pell falls ill. Home and work collide | Home pressure peak |
| 21 | Fork in the Road | Standard | Choose Line, Union, or Review Track | Branch selection |

### Year 4: The Floor (Section Chief)
| # | Shift | Type | Key beat | New mechanic |
|---|---|---|---|---|
| 22 | Your Own Floor | Standard | First time running a section | Referral Desk, staff roster |
| 23 | Budget Season | Standard | Equipment vs. kindness trade-offs | Budget screen |
| 24 | Spot Audit | Audit | You audit your own staff | Expose / coach / cover |
| 25 | State Visit | Ceremony | Torrek delegation. Directive Zero escalates | Perfection mode, hidden security rules |
| 26 | The Annex | Crisis | Infiltrate Records to find Tobin's file | Cross-reference puzzle |
| 27 | Haske's Confession | Standard | Haske reveals he is the Lamplighter | Loyalty decision |

### Year 5: The Gate (Director Candidate)
| # | Shift | Type | Key beat | New mechanic |
|---|---|---|---|---|
| 28 | The Accord Ends | Lockdown | Marrow offers the Directorship. Closing protocol | Policy sliders |
| 29 | The Hearing | Audit | Your ledger on trial. Past applicants testify | Ledger recall, cameo payoffs |
| 30 | Last Queue Before the Bridge Closes | Surge | Mass crossing. Everything you built pays off | Final surge, all tools |
| 31 | The Door | Crisis | Final choice: sign, repeal, publish, or walk away | Ending selection |
| 32 | Epilogue Shift | Standard | One quiet shift reflecting the ending | Ending-specific |

### Branch variants (Year 4-5)
- **Union Track:** replaces S22-24 with Guild negotiation and a strike beat.
- **Review Track:** replaces S22-24 with audits of other inspectors (deduction mini-mode).
- All branches share S25-32 with variant scenes.

---

## 17. Procedural Content and Fairness

### 17.1 The Truth Model
Each applicant is generated as a **ground-truth record** first, then rendered into documents.

```yaml
applicant:
  id: A-4471
  identity: { name: "Lena Voss", dob: "1941-03-12", origin: "Free Cantons", address: "14 Millstone Row" }
  purpose: "Visit sister, 6 days"
  cargo: ["clothes", "insulin", "seed packet"]
  honesty_profile: honest_but_flawed   # honest | honest_but_flawed | forger | smuggler | desperate | plant
  flaws: [ { doc: health_slip, field: date, delta: +1day } ]
  tells: [ nervous_hands ]
  recurring: false
```

### 17.2 Generation pipeline
1. **Pick archetype** and honesty profile (weighted by shift type and Year).
2. **Build truth record** (identity, purpose, cargo).
3. **Render documents** from the truth record.
4. **Mutate:** inject discrepancies relevant to the **currently active Directives**.
5. **Generate testimony** from the truth model, including tells.
6. **Validate:** the rule evaluator must produce a **single correct ruling** (or flag a Gray Rule intentionally).

### 17.3 Fairness validator (run at build time and at runtime)
- Every discrepancy must be **visible** with available tools at that rank.
- No ruling can depend on a clue the player had no way to access.
- Gray Rules must display **which cards conflict** on demand.
- Dead-end puzzles (unsolvable queues) are rejected and regenerated.

### 17.4 Authored vs. procedural
| Content | Count at launch |
|---|---|
| Authored recurring characters | 45 (30 story-critical) |
| Procedural archetypes | 200+ |
| Document types | 12 |
| Directive cards | 120 (60 standard, 25 emergency, 20 secret, 15 doctrine/exemption) |
| Home vignettes | 80 |
| Briefing bulletins | 150 lines, templated |

### 17.5 Balance targets
| Metric | Target |
|---|---|
| Accuracy of new players, Year 1 | 70-80% |
| Accuracy of average players, Year 3 | 65-75% (with more rule conflicts) |
| Queue time per shift | 5-10 min (total shift 12-22 min, see §25) |
| Citation per shift (average) | 1-2 |
| Directive Mode median run | 60-90 min |
| PvP match | 15-20 min |

### 17.6 Difficulty options
- **Clerk's Grace:** longer timers, fewer citations, extra hints.
- **Standard.**
- **Strict Ministry:** tighter timers, more conflicts, fewer Waivers.
- Options never change story outcomes, only pressure.

---

## 18. UX/UI and Accessibility

### 18.1 Desk layout
- **Centre:** counter where documents land.
- **Left:** Binder (tabs: Active, Pinned, Conflicts, Notes).
- **Right:** tool tray (magnifier, UV, stamps, interrogation).
- **Top:** clock, queue pressure, patience bar.
- **Bottom:** radio and referral messages.
- Tactile: drag to slide, double-tap to flip, press-and-hold to magnify.

### 18.2 Information design
- Rule conflicts glow with a **Conflict Stamp** icon.
- Pin up to 3 Directives to the edge of the desk.
- Discrepancy highlights are **off by default**; players can mark suspicious fields (the game then confirms or corrects in Debrief).
- A "case notes" scratchpad on the desk.

### 18.3 Accessibility
| Feature | Details |
|---|---|
| Timers | Adjustable up to "no timer" |
| Vision | Colourblind modes, high-contrast, text scaling up to 200% |
| Dyslexia | Alternate font option |
| Motor | Hold-to-confirm and click-to-toggle alternatives for drag |
| Audio | Full subtitles, visual alerts for audio cues |
| Cognitive | Rule recap button, rule highlight mode (Clerk's Grace) |
| Content | Content warnings, skip-scene option for heavy beats |
| Controls | Full rebinding, controller and touch support |
| Language | Localisation-ready from day one (text-heavy game) |

---

## 19. Art and Audio Direction

### 19.1 Art
- **Style:** 2D, hand-drawn paper textures, muted palette (olive, ash, rust, cream), brutalist architecture silhouettes.
- **Documents:** high detail, readable at zoom, believable typography (typewriter, stamped ink, handwritten notes).
- **Characters:** expressive portraits with limited animation. Faces change as the story advances.
- **Home:** warm lamp light vs. cold desk light.

### 19.2 Audio
- **SFX:** heavy stamp thunk, pneumatic tube whoosh, paper slide, radio static, rain on the shed roof.
- **Music:** sparse analog synth, low brass, brushed percussion. Themes per faction. Dynamic layers rise with queue pressure.
- **Voice:** none for dialogue (text only) except radio bulletins and occasional applicant barks in a constructed accent-free language.

### 19.3 Visual storytelling
Lantern doodles, coffee rings, torn corners, and handwriting on documents deliver story beats without dialogue.

---

## 20. Technical Design

### 20.1 Engine and stack
- **Engine:** Godot 4 recommended (2D-first, lightweight). Unity is a viable alternative.
- **Rule engine:** data-driven DSL (YAML/JSON) evaluated by a **deterministic evaluator** shared by client, server, and the fairness validator.
- **Document renderer:** template-based with layered mutation (fonts, seals, stains).
- **Server:** authoritative turn-based match server (WebSocket). Stores ledgers, ratings, and case records.
- **Saves:** local plus cloud. Ledger is append-only for easy replay and Annex browsing.

### 20.2 Rule schema (excerpt)
```yaml
directive:
  id: D-rail-embargo
  type: origin
  issuer: ministry
  condition:
    all:
      - { field: arrival.mode, eq: rail }
      - { field: identity.origin, eq: free_cantons }
  action:
    require: { doc: health_slip, field: date, within_days: 3 }
  severity: minor
  sunset_shifts: 4
  tags: [rail, health, cantons]
  conflicts_with: [D-medical-priority]
```

### 20.3 Netcode
Turn-based, so latency is non-critical. Server validates every ruling. Case data (documents, testimony, luggage) is signed, preventing client-side cheating. Async mode uses the same data model with delayed play.

### 20.4 Telemetry (opt-in)
Accuracy per Directive, time per applicant, most-missed discrepancy types, rule conflict choices, drop-off shift, PvP win rates by objective, trace-detection rates.

### 20.5 Tools
- **Directive editor** with fairness preview.
- **Applicant sandbox:** generate 1,000 applicants for a given Directive set and check solvability.
- **Narrative editor** for ripple chains and flags.
- **Mod support (P2):** Directive packs, document skins, community border scenarios.

---

## 21. Scope, Production Plan, Risks

### 21.1 Scope priority
| Priority | Includes |
|---|---|
| **P0 (launch)** | Career Years 1-5 (Line Track), Directive engine, Home loop, Directive Mode, Counter 1v1 live, ledger/ripples, 8 headline endings + 4 early exits + Fork Points, 24 P0 desk tools, Manifest and Evidence Grades |
| **P1 (launch window)** | Union Track, Dossier by Post (async), Lantern Forgers link, Annex, management layer polish |
| **P2 (post-launch)** | Review Track, Two-Booth Relay, Ghost Dossiers, mod support, tablet/Switch |

### 21.2 Milestones
| Phase | Duration | Deliverable |
|---|---|---|
| **Pre-production** | 3 months | Desk prototype, rule engine, 3 document types, 10 Directives, tone pitch |
| **Vertical slice** | 3 months | Year 1 S1-S3 polished, Directive draft loop, 1v1 PvP prototype, art and audio target |
| **Alpha** | 6 months | Years 1-3 complete, Home loop, Counter online (closed), Directive Mode |
| **Beta** | 4 months | Years 4-5, all endings, balance, localisation, accessibility pass |
| **Launch + live ops** | ongoing | Seasons, Dossier by Post, Union Track |

**Indicative team (core):** 1 game director, 2 designers (systems, narrative), 1 writer, 3 engineers (gameplay, backend/network, tools), 2 artists (UI/documents, characters), 1 audio, 1 QA, 1 producer.

### 21.3 Risks and mitigations
| Risk | Impact | Mitigation |
|---|---|---|
| Two games in one (campaign + PvP) | Scope creep | Shared Desk, Rule, and Generator. PvP is "human as case source" |
| Rule conflicts feel unfair | Frustration | Fairness validator, "Why?" debrief, Conflict Stamp, Clerk's Grace |
| Repetition in long runs | Fatigue | Authored cast plus procedural mix, new mechanic every 2 shifts |
| Low PvP population | Dead queues | Ghost applicants, async mode, AI inspectors |
| Toxicity | Community harm | Templated chat, reporting, behaviour-based matchmaking |
| Emotional heaviness | Burnout | Humour beats, warm Home scenes, pacing rule, content options |
| Text volume | Localisation cost | Templates, tagging, locked glossary, early LQA |
| Forging tools being too powerful | PvP imbalance | Trace system, rating-based tools, seasonal rebalancing |

---

## 22. Business and Metrics

### 22.1 Model
- **Premium** PC release (target price $19.99). **Multiplayer included.** No pay-to-win.
- **Optional cosmetics:** stamps, desk items, seals, booth skins.
- **Expansions:** "Another Border" campaigns (new nation, new Directive sets).
- Ports: tablet and Switch after launch.

### 22.2 Marketing hooks
- "Write your own laws, then try to cross them."
- Short clips of Conflict Stamp moments and forger reveals (highly streamable).
- Community events: weekly Directive Seeds, "Forger of the Week."
- Demo: Year 1 + 1 PvP match.

### 22.3 KPIs
| Area | Metric |
|---|---|
| Onboarding | Tutorial completion, Shift 3 retention |
| Campaign | Shift 7 and Shift 14 retention, ending distribution, time per shift |
| Replay | Directive Mode runs per player, New Game+ rate |
| PvP | Matches per week, role balance, concede rate |
| Fairness | "Why?" views, Conflict Stamp complaint rate |
| Community | Reports per 1k matches, Annex shares |

---

## 23. Real-Life Grounding Layer

### 23.1 Principle: plausible, not photographic
Someone who has queued at a real border, filled in an official form, or worked a long office shift should recognise the **texture and pressure**, without the game becoming a training manual.

1. **Real process, fictional world.** Procedures mirror how real inspection systems work (screening, secondary review, rights, appeals) inside an invented country set.
2. **Real error on both sides.** Documents contain honest mistakes. Inspectors make mistakes. Systems go down.
3. **Real institutional pressure.** KPIs, quotas, audits, staffing gaps, budgets.
4. **Real consequences.** Detentions have clocks, refusals can be appealed, records persist.
5. **Respect for people.** No real nations, ethnic groups, or religions. Applicants are people first. Profiling shortcuts do not pay off.
6. **Abstraction on forgery.** Forging and detecting are game systems (Ink, Traces, Evidence), never accurate how-to instruction.

**Advisory panel (production):** retired border/immigration officers, immigration and refugee lawyers, document examiners, union representatives, sensitivity readers, occupational-health specialists (fatigue). Reviews at Pre-production, Vertical Slice, and Beta.

### 23.2 Procedure model
`Manifest → Primary Inspection (Desk) → [Secondary Inspection] → Disposition → Appeal / Review → Records`

| Disposition | Meaning | Unlock |
|---|---|---|
| **Admit** | Entry granted | Y1 S1 |
| **Deny (Refuse)** | Turned back with a reason code and a written Refusal Notice | Y1 S1 |
| **Detain** | Held in the Holding Room pending review (12-hour clock) | Y1 S5 |
| **Seize** | Goods taken, receipt issued; applicant may still proceed | Y2 S12 |
| **Secondary** | A colleague performs deeper checks. Result returns after ~3 applicants | Y3 S15 |
| **Admit with Conditions** | Limited stay, report to a local office, no work. Recorded on a Conditional Entry Card | Y3 S18 |
| **Defer** | "Return tomorrow with X." Applicant gets a Deferral Slip | Y3 S18 |
| **Refer out** | Hand to Police or Health Service | Y4 S22 |

**Why this matters:** real systems have middle options. Each has its own failure mode: Conditions are only as good as the follow-up (nobody checks, so a ripple appears later), and a Deferral can strand someone with nowhere to sleep.

### 23.3 Manifests and risk-based planning
At Briefing you receive a **Manifest**: expected trains, trucks, and ferries with partial passenger lists, covering roughly 60% of the day's queue.
- **Accuracy is about 85%.** Some entries are wrong (typos, late changes). Never treat a Manifest as proof.
- **Risk sources:** Ministry flags, Bureau watch bulletins, Lantern tips, and Guild gossip. Each has a **reliability score** that moves with your ledger: tips that prove wrong lose trust.
- **Use:** pick your tool loadout, expect Gray Rule collisions, mark persons of interest.
- **Rule:** a flag is an **Indicator**, never evidence (see Evidence Grades, §24.6).
- Example in Appendix F.

### 23.4 Applicants as people
**Applicant mix by Year**

| Group | Y1 | Y3 | Y5 |
|---|---|---|---|
| Daily commuters and workers | 40% | 30% | 25% |
| Families and visitors | 20% | 20% | 20% |
| Traders and drivers | 15% | 17% | 15% |
| Seasonal labour | 8% | 10% | 8% |
| Students and pilgrims | 7% | 7% | 7% |
| Medical and elderly | 5% | 7% | 10% |
| Officials, press, couriers | 3% | 5% | 7% |
| Displaced / seeking shelter | 2% | 4% | 8% |

**Human texture (implemented as systems, not flavour text)**
- **Language:** some applicants speak only Torrekish or Cantonal. Use Phrase Cards or the Interpreter Line. Interpreters are slow, and sometimes wrong.
- **Disability and access:** a hearing-impaired applicant needs written questions. Someone with an injured hand can't give a clean signature or print. These are **benign anomalies**, not lies.
- **Children and unaccompanied minors:** you cannot simply refuse. A **Welfare Referral** protocol triggers.
- **Medical emergencies:** a collapsed applicant **pauses the queue** and demands a decision (call Health, keep going, or send them back).
- **Cultural items:** fictional customs and sensitive items (shrine cloths, ritual tools). A **Sensitive Items Protocol** applies: hands-off unless corroborated, with a Dignity cost if you search anyway.
- **Emotion:** fear, anger, and grief affect behaviour. An anxious honest person looks a lot like a guilty one.

**Benign anomalies**
Real paperwork is messy. The share of discrepancies that are **innocent** grows by Year so players learn to separate "odd" from "wrong":

| Year | Y1 | Y2 | Y3 | Y4-5 |
|---|---|---|---|---|
| Benign share of discrepancies | 30% | 40% | 50% | 55% |

Examples: name-order and transliteration differences, married names, typos at the issuing office, expiry by a weekend, worn stamps, replacement documents, nervousness caused by fear of officials.

### 23.5 Documents as real paperwork
**Lifecycle:** Issue → Endorse (amendments) → Renew → Replace → Report lost/stolen.

**Layered features** (fictional, era-appropriate)

| Layer | Examples | Examined with |
|---|---|---|
| Paper | Watermark, fibres, thickness | Backlight, UV Lamp |
| Print | Fine-line patterns, microtext, serial perforation | Magnifier, Specimen Book |
| Binding | Stitching, page order, replaced leaves | Binding Probe |
| Personalisation | Photo, signature, descriptors, fingerprints | Height Gauge, Signature Comparator, Fingerprint Kit |
| Stamps and seals | Entry/exit stamps, date wheels, embossed seals | Stamp and Seal Catalog, Raking Lamp |

**The 12 document families (launch):** Transit Passport, Entry Writ, Health Slip, Work Docket, Sponsor Letter, Customs Declaration, Vehicle Pass, Student Permit, Medical Courier Badge, Press Badge, Family Reunification Certificate, Transit Visa.

**Systems that make it feel real**
- **Cumulative stay rule** (example: 42 days in any 120). Needs stamp history plus the Date Calculator.
- **Issuing-office quirks:** some offices always abbreviate a province, or use a certain ink. The Specimen Book records these, so deduction stays fair.
- **Lost and Stolen bulletin:** serial numbers posted on the Bulletin Board, checked via Records Terminal.
- **Document versions:** a passport design changes after a given year. A "too new" or "too old" layout is a clue.

### 23.6 Rights and procedure as gameplay
| Right / procedure | How it appears | If skipped |
|---|---|---|
| Reasonable cause for intrusive checks | **Legal Basis prompt** (§24.7) | Complaint, citation |
| Detention clock (12 h, extendable once by the Chief) | Holding Board timers | Automatic Review, a newspaper story |
| Notify consulate / next of kin | Radiophone call plus Form C-2 | Family turns up at the gate, Bureau flag |
| Interpreter | Interpreter Line on request | Misunderstanding, false testimony conflict |
| Written reasons | Refusal Notice with a code | Appeal rejected, Hearing penalty |
| Appeal | Appeal Slip goes to the Appeals Desk (answer returns 3-6 shifts later) | Mercy/Truth penalty, ledger flag |
| Complaints | Complaint Box (applicants and staff can file) | Feeds the Bureau's Review |
| Record retention | Annex purge schedule | Some records vanish (Directive Zero hides here) |
| Whistleblower channel | Guild, Press, Bureau, or Lantern | Branch-specific consequences |

These rights are also the **dramatic spine of Year 5**: the Hearing (S29) checks whether you followed them.

### 23.7 The job around the job
| System | Description |
|---|---|
| **Break Room** | Mid-shift break (30-60 s, skippable). Coffee, rumours, a human beat. Rumours act as soft intel |
| **Handover Logbook** | Previous shift's notes: equipment faults, flagged persons. Your own notes persist |
| **Locker and Noticeboard** | Union notices, shift rotas, personal mail |
| **Training Seminars** | Optional 2-minute lessons that grant a **Proficiency** perk (e.g. faster Magnifier) |
| **KPI Board** | Throughput, average handling time, discrepancy find rate, false refusal rate, secondary rate, complaint rate |
| **Performance Review** | End-of-Year review that sets pay and promotion |
| **Overtime and sick leave** | Overtime pays 1.5x but drains Composure. Sick leave costs wages but restores Composure |
| **Equipment faults** | Teletype jam, dry stamp pad, dim lamp (see §24.8) |
| **Understaffing** | Skeleton Crew shifts, absences, trainee mistakes |
| **Weather** | Rain: damp documents. Frost: stiff stamp pad. Heat: faster Composure drain |

### 23.8 Bias, disparity, and the ledger as a mirror
- **Disparity Report** arrives in Y3 S18 and at each Year review: refusal rate by origin, by document type, and by shift, compared against the **baseline expected from actual discrepancy rates**.
- It shows where Directives, or **your own habits**, skew outcomes. Sometimes the skew is the rule's fault, sometimes yours.
- **Indicator reliability** is shown honestly. Example Debrief line: *"Nervous hands: 31% of nervous applicants were violators. 29% of calm ones were."* Appearance and manner never become a reliable shortcut.
- The Ministry, Press, Guild, and Lantern all react to the Report, and it becomes evidence in **The Open Gate** and **The Quiet Reformer** paths.

### 23.9 World state and economy
| Variable | Range | Drives |
|---|---|---|
| **Tension with Torrek** | 0-10 | Lockdowns, State Visits, Emergency Directives |
| **Cantons trade volume** | Low-High | Trader share, Chamber pressure, quotas |
| **Public mood** | Hostile-Hopeful | Crowd behaviour, Press coverage, Guild strength |
| **Epidemic risk** | 0-5 | Health Slip rules, medical applicants, Quarantine Directives |
| **Harvest** | Poor-Good | Seasonal labour surges |
| **Cost-of-living index** | +3-6% per Year | Rent, food, medicine prices |

- **Daily newspaper** (4-6 lines at the start of each Home phase) and **radio bulletin** report the world and reflect your influence ("Delays at Kessel blamed on staff shortage").
- **Pay slip realism:** wage tax, Guild dues, overtime lines. Prices shift with events.

### 23.10 Safeguards
Fictional world and cultures, sensitivity reviews on all applicant writing, content warnings with skip options for heavy scenes, and no real-world procedural detail on document fraud.

---

## 24. Expanded Desk Toolkit

### 24.1 Design principles
1. **Every tool answers a question** ("Is this ink fresh?", "Does this person's trade hold up?").
2. **Every tool has a cost** (time, Composure, consumables, dignity, legal exposure).
3. **No solve button.** Tools produce evidence, not verdicts.
4. **Slow introduction.** At most 2 new tools per shift (3 in Budget Season).
5. **Every forgery trace has a tool** (ties to the PvP Trace System, §14.5).
6. **Proportionality:** more intrusive tools need more justification (§24.7).

### 24.2 Desk space and loadout
- **Core (always on the desk):** Binder (rulebook), Stamp Set, Notes Pad.
- **Loadout slots:** the rest of the toolkit competes for slots, chosen at Briefing.

| Year | Slots |
|---|---|
| Y1 | 4 |
| Y2 | 6 |
| Y3 | 8 |
| Y4 | 9 |
| Y5 | 10 |

- **Quick Kits:** preset loadouts (Standard, Rail, Merchants, Night, Inspection-Heavy). Manifest and Directives get the game to **suggest** a kit.
- **Chief's Kit (Y4+):** set a default kit for your whole section.

### 24.3 Cost model
| Cost | Meaning |
|---|---|
| **Time** | Seconds drained from the applicant's patience bar and the shift clock |
| **Composure** | Mental load. Heavy tools drain more |
| **Consumables** | Ink, tape stock, swabs, bulbs |
| **Dignity** | How intrusive the tool is. Feeds Mercy/Truth ripples and complaint risk |
| **Legal basis** | Required justification level (§24.7) |
| **Condition** | Wear that degrades results until maintained (§24.8) |

### 24.4 The catalog
**Legend:** P0 = launch, P1 = launch window, P2 = post-launch. "Counter-trace" = the PvP forgery trace this tool detects.

**A. Document examination (9)**

| Tool | Unlock | P | How you use it | Reveals | Cost / limit | Counter-trace |
|---|---|---|---|---|---|---|
| Magnifier | Y1 S2 | P0 | Hold over a field, scroll to zoom | Fine print, seal edges, overwriting | 1-2 s per zoom. Lens smudges | Seal edge softness |
| Date Calculator | Y1 S3 | P0 | Slide a dial between two dates | Day counts, expiry windows, stay limits | 2 s. You still decide | Date alteration |
| Specimen Book | Y1 S5 | P0 | Flip to country/year page and compare | Genuine layout, typeface, seal, issuing-office quirks | 3-5 s. Can be out of date | Template errors |
| Stamp and Seal Catalog | Y2 S9 | P0 | Match a stamp to its register | Real vs. copied stamps, date-wheel patterns | 3 s. Registered stamps only | Seal copying |
| UV Lamp | Y2 S10 | P0 | Drag lamp across the page inside the hood | Fluorescent fibres, erased or altered ink | 2 s. Bulb lasts ~30 shifts | Ink forgery |
| Backlight Table | Y3 S21 | P1 | Lay the document on the light table | Watermarks, thickness, patched areas | 3 s. Uses a slot | Paper thinning |
| Raking Lamp | Y3 S19 | P1 | Angle the lamp with a slider | Embossing, erasure scars, impressed writing | 3 s | Erasure |
| Binding Probe | Y4 S22 | P1 | Flip pages with a probe | Replaced pages, re-stitching, missing leaves | 3 s | Page swap |
| Solvent Swab | Y4 S23 | P2 | Dab a non-essential area | Fresh vs. aged ink | Consumable. **Damages the document** (Dignity/legal cost) | Fresh ink |

**B. Identity verification (6)**

| Tool | Unlock | P | How you use it | Reveals | Cost / limit | Counter-trace |
|---|---|---|---|---|---|---|
| Height Gauge | Y2 S11 | P0 | Applicant stands against marks on the booth frame | Height within tolerance | 2 s. Hats and shoes matter | Photo swap |
| Scale | Y2 S11 | P0 | Place person or luggage on the platform | Weight vs. declared or described | 2 s. Needs calibration | Hidden items |
| Signature Comparator | Y2 S13 | P0 | Applicant signs, you overlay the passport signature | Stroke rhythm and shape | 5 s. Injured hands cause benign mismatches | Forged identity |
| Marks Chart | Y3 S17 | P1 | Check scars/marks against passport descriptors | Distinguishing marks | 3 s. Dignity cost if invasive | Photo swap |
| Fingerprint Kit | Y3 S19 | P0 | Ink pad and card, compare to record | Print match to prior record or issue card | 8 s. Smudges. Needs Legal Basis | Identity swap |
| Photo Overlay | Y4 S25 | P1 | Transparent overlay on the live face | Proportion consistency | 4 s. Age and injury cause false mismatches | Photo swap |

**C. Interview and communication (6)**

| Tool | Unlock | P | How you use it | Reveals | Cost / limit | Counter-trace |
|---|---|---|---|---|---|---|
| Question Deck | Y2 S8 | P0 | Choose up to 3 cards (4 at Y4): Purpose, Itinerary, Sponsor, Origin, Trade, Timeline | Testimony vs. documents, tells | 4-6 s each. Composure | Script stiffness |
| Phrase Cards | Y2 S12 | P1 | Show a card in the applicant's language | Basic communication | Limited vocabulary | n/a |
| Interpreter Line | Y3 S16 | P0 | Ring the interpreter pool | Accurate testimony from non-Halvani speakers | 10-20 s wait. Occasional mistranslation | Script (language) |
| Atlas and Gazetteer | Y3 S18 | P1 | Look up claimed town, route, landmarks | Whether origin answers hold up | 5 s | Fake origin |
| Trade Handbook | Y3 S21 | P1 | Look up occupation basics | Whether trade answers hold up | 5 s | Fake occupation |
| Tape Recorder | Y4 S24 | P1 | Start recording an interview | Creates evidence and protects you at the Hearing | Tape stock. Some applicants freeze | n/a |

**D. Luggage and cargo (6)**

| Tool | Unlock | P | How you use it | Reveals | Cost / limit | Counter-trace |
|---|---|---|---|---|---|---|
| Open-Case Search | Y2 S12 | P0 | Open bags on the tray | Items vs. declaration | 10-20 s. Level 3 basis. Dignity cost | Hidden items |
| Tariff Book and Adding Machine | Y2 S12 | P1 | Look up goods, crank the machine | Duty owed, under-declaration | 6 s. Arithmetic is yours | Under-declaration |
| Agricultural Swab Kit | Y3 S20 | P1 | Swab seeds or soil | Banned seeds, pests | Consumable. 5 s | Seed smuggling |
| Seizure Receipt Book | Y3 S16 | P1 | Write a receipt, tear the carbon | Record of seized goods, protects against theft claims | 6 s | n/a |
| X-ray Cabinet | Y4 S23 | P0 | Slide the bag in, read the shadow | Dense or hidden objects | 8 s. False shadows. Budget item | Hidden compartment |
| Handler Call | Y4 S23 | P1 | Radio the detection-dog handler | Alert / no alert (never explains why) | 60-90 s to arrive. Limited availability | Contraband |

**E. Records and communications (5)**

| Tool | Unlock | P | How you use it | Reveals | Cost / limit | Counter-trace |
|---|---|---|---|---|---|---|
| Bulletin Board | Y1 S3 | P0 | Clipboard of daily notices | New Directives, specimen updates, lost/stolen lists | Free. Reading costs time | n/a |
| Handover Logbook | Y1 S5 | P0 | Read and write notes | Previous shift's flags, equipment faults, your own notes | Free | n/a |
| Radiophone | Y2 S14 | P0 | Dial an office | Confirm with Customs, Health, Bureau, Consulate, Chief | 15-40 s. Limited calls per shift. Calls are logged | n/a |
| Pneumatic Tube | Y3 S15 | P0 | Send a capsule to Annex or Chief | Verification returns after 3-5 applicants | Applicant waits in Holding or proceeds with conditions | n/a |
| Records Terminal | Y3 S17 | P0 | Type name or serial on the teletype | Watchlist, prior crossings, sponsor registry, lost/stolen | 20-60 s latency. "Line down" events. Queries are logged | Re-used identity |

**F. Procedure and paperwork (5)**

| Tool | Unlock | P | How you use it | Reveals / effect | Cost / limit |
|---|---|---|---|---|---|
| Date Stamp | Y1 S2 | P0 | Set the date wheel at shift start | Correct entries. A mis-dated stamp earns a citation | 5 s chore |
| Form Pad | Y1 S6 | P0 | Tick boxes: Refusal R-1, Referral R-2, Detention D-5, Seizure S-1, Consulate C-2 | Documented reasons raise Evidence Grade and protect you at the Hearing | 4-8 s per form. Paperwork Assist autofills |
| Holding Board | Y3 S15 | P0 | Track detainees, timers, interpreters | Detention clocks and who is waiting | Capacity 6 |
| Conditional Entry Cards | Y3 S18 | P1 | Issue limited entry | A safer middle option | Follow-up not guaranteed |
| Appeal Slips | Y3 S20 | P1 | Hand to a refused applicant | Appeal outcome returns later | 3 s. Some Directives discourage use |

**G. Personal and workplace (5)**

| Tool | Unlock | P | How you use it | Effect | Cost / limit |
|---|---|---|---|---|---|
| Thermos and Tin | Y1 S2 | P0 | Sip between applicants | Restores Composure | 3 uses per shift |
| Locker Key | Y1 S3 | P0 | Enter the Break Room | Rumours, break scenes | Time |
| Family Pin-Up | Y1 S4 | P0 | Pin Pell's drawings to the desk | Passive Composure regen. Drawings change with your choices | Heavy scenes shift mood |
| Personal Radio | Y2 S10 | P1 | Tune in | World news, Directive hints | Small Composure drain (distracting) |
| Union Card | Y2 S12 | P1 | Show at Review or audit | Summon a Guild steward | Once per Year |

**Totals:** 3 core tools + 42 catalog tools (24 P0, 17 P1, 1 P2).

### 24.5 Unlock schedule (pacing)
| Year | New tools | Shift by shift |
|---|---|---|
| **Y1 (10)** | Magnifier, Date Stamp, Thermos (S2) · Date Calculator, Bulletin Board, Locker Key (S3) · Family Pin-Up (S4) · Specimen Book, Handover Logbook (S5) · Form Pad (S6) | Slowest curve. Tutorial pacing |
| **Y2 (12)** | Question Deck (S8) · Stamp Catalog (S9) · UV Lamp, Personal Radio (S10) · Height Gauge, Scale (S11) · Phrase Cards, Open-Case Search, Tariff Book, Union Card (S12) · Signature Comparator (S13) · Radiophone (S14) | Interrogation and customs arrive |
| **Y3 (14)** | Pneumatic Tube, Holding Board (S15) · Interpreter Line, Seizure Receipt (S16) · Records Terminal, Marks Chart (S17) · Atlas, Conditional Entry Cards (S18) · Fingerprint Kit, Raking Lamp (S19) · Appeal Slips, Agri Swab (S20) · Backlight, Trade Handbook (S21) | Records and rights arrive |
| **Y4 (6)** | Binding Probe (S22) · X-ray, Handler Call, Solvent Swab (S23) · Tape Recorder (S24) · Photo Overlay (S25) | Equipment and evidence |
| **Y5 (0)** | None. You master what you have | Mastery and consequences |

### 24.6 Evidence Grades (how tools work together)
Tools are grouped by **evidence family**: **Paper**, **Person**, **Testimony**, **Records**, **Cargo**.

| Grade | Definition | Effect |
|---|---|---|
| **Indicator** | A single weak signal (manifest flag, a tell, a tip, one tool) | Justifies Level 1-2 actions only |
| **Corroborated** | Two **different families** agree | Justifies Level 3. Protects you in Review |
| **Documented** | Corroborated plus a Form Pad entry or a Tape Recording | Justifies Level 4. Protects you at the Hearing. Raises Truth |

- **Good-faith rule:** a wrong ruling backed by **Documented** evidence earns no citation (only a Mercy ripple). A wrong ruling backed by an **Indicator** earns a citation.
- Two tools in the **same family** count once, so spamming lamps gains nothing.
- **Set bonuses** (efficiency, not power): *Watermark Pair* (Backlight + UV), *Origin Check* (Atlas + Trade Handbook + Question Deck), *Paper Trail* (Records Terminal + Pneumatic Tube + Logbook), *Customs Kit* (Tariff Book + Open-Case + Receipt Book).

### 24.7 Proportionality ladder (legal basis)
| Level | Action | Required basis | Dignity cost |
|---|---|---|---|
| **0** | Observe | None | 0 |
| **1** | Ask questions | None | 0 |
| **2** | Instruments (lamps, scale, calculator, catalogs) | Any Indicator | 0 |
| **3** | Search or print (open case, fingerprints, swabs, X-ray, Marks Chart) | Corroborated, or a Directive that mandates it | +1 |
| **4** | Hold (Detain, long interview, strip-down tests if a Directive requires) | Corroborated plus Form D-5 | +2 |

- Acting above your basis produces a **Complaint** and possibly a citation, even if you find something.
- The Legal Basis prompt shows which clue satisfies each level, so rules are learnable.

### 24.8 Condition and maintenance
| Item | Wears by | Symptom | Fix (5-10 s lull task) | Budget lever |
|---|---|---|---|---|
| Stamp pad | Use | Faint stamps | Re-ink | Cheap |
| UV Lamp | Hours | Dim results | Swap bulb | Medium |
| Teletype | Jams | "Line down" delay | Clear paper | Chief's tech support |
| Magnifier | Smudges | Blurry zoom | Wipe lens | Free |
| Scale | Drift | Readings off by a few grams | Calibrate | Medium |
| Tape Recorder | Stock | No recording | Replace reel | Consumable |

Symptoms are always **visible** (a dim lamp looks dim), so failures stay fair.

### 24.9 Interaction design
Five interaction archetypes cover all 45 tools (smaller engineering footprint):

| Archetype | Gesture | Tools |
|---|---|---|
| **Hold-over** | Hold and drag over the document | Magnifier, UV Lamp, Raking Lamp, Photo Overlay |
| **Place-on** | Drop document or item on a surface | Backlight, Scale, Fingerprint, Signature Comparator |
| **Look-up** | Open a reference and compare | Specimen Book, Catalog, Atlas, Trade Handbook, Tariff Book |
| **Call / send** | Dial or send a capsule, wait for an answer | Radiophone, Pneumatic Tube, Records Terminal, Handler Call |
| **Ask** | Choose cards and listen | Question Deck, Phrase Cards, Interpreter Line, Tape Recorder |

**Accessibility:** hold-to-confirm for all gestures, **Quick Use** (tap the tool, then the field), **Auto-Apply** in Clerk's Grace, screen-reader summaries of tool results, and colourblind-safe lamp overlays.

### 24.10 Tools in The Counter (PvP)
- The Inspector picks a **6-tool kit** at match start.
- The Applicant sees only the **Kit Class** (Document-heavy, Records-heavy, Interview-heavy, Cargo-heavy) and plans the Workshop around it.
- Tool time costs apply to the 90-120 s inspection clock.
- **Seasonal rotation:** each season gives one tool a "reduced reliability" tag to keep the meta fresh.

### 24.11 Tool health metrics
Telemetry flags any tool used in **under 10% of shifts** where it is available (it's pointless) or used in **over 90%** (it's a solve button). Target: every tool matters at least once every 3 shifts.

---

## 25. Playtime Budget and 8-10 Hour Pacing

### 25.1 Targets
| Player type | Behaviour | Campaign time |
|---|---|---|
| **Fast** | Skips optional content, uses Quick Home and Fast Briefing | 7.0-7.5 h |
| **Median (design target)** | Reads most scenes, normal pace, one or two retries | **8.5-9.5 h** |
| **Thorough** | Optional content, tool exploration, several retries | 10-11 h |
| **Completionist** | All branches, Reopen to every ending, Annex deep run | 20-25 h |

**Goal:** 80% of finishers land between **7.5 and 10.5 hours**.

### 25.2 Time budget (median, 540 minutes)
| Component | Minutes | Notes |
|---|---|---|
| The Queue (all shifts) | 224 | Avg 7 min per shift (range 3-10) |
| Briefing and Manifest | 40 | ~1.25 min per shift |
| Mid-shift Break Room | 24 | Optional, ~0.75 min per shift |
| Debrief | 40 | ~1.25 min per shift |
| Home phase | 76 | ~2.4 min per shift |
| Special story scenes | 64 | Haske's Confession, the Hearing, the Door, etc. |
| Management / Referral / Branch extras | 32 | Years 3-5 |
| UI, transitions, tutorials | 40 | Mostly Year 1 |
| **Total** | **540 (9.0 h)** | |

### 25.3 Shift-by-shift time table
| # | Shift | Type | Queue | Total |
|---|---|---|---|---|
| 1 | First Stamp | Standard | 6 | 16 |
| 2 | The Line Gets Longer | Standard | 6 | 14 |
| 3 | Rainy Tuesday | Standard | 6 | 13 |
| 4 | Old Ferenc | Standard | 6 | 13 |
| 5 | Lantern in the Margin | Surge | 7 | 14 |
| 6 | Count the Cost | Audit | 7 | 14 |
| 7 | Probation Review | Standard | 6 | 14 |
| | **Year 1** | | **44** | **98** |
| 8 | A Window of Your Own | Standard | 7 | 16 |
| 9 | Two Rules, One Man | Standard | 7 | 17 |
| 10 | Cold Snap | Standard | 6 | 15 |
| 11 | The Courier's Dilemma | Standard | 7 | 16 |
| 12 | Quota Week | Surge | 8 | 15 |
| 13 | Dalia's Booth | Skeleton Crew | 8 | 17 |
| 14 | Year-End Review | Audit | 7 | 16 |
| | **Year 2** | | **50** | **112** |
| 15 | The Trainee | Standard | 7 | 17 |
| 16 | The Flood | Crisis | 10 | 22 |
| 17 | Sealed Orders | Lockdown | 8 | 18 |
| 18 | Press Pass | Standard | 7 | 16 |
| 19 | The Lamplighter Speaks | Night Shift | 8 | 18 |
| 20 | Fever Night | Night Shift | 7 | 17 |
| 21 | Fork in the Road | Standard | 7 | 18 |
| | **Year 3** | | **54** | **126** |
| 22 | Your Own Floor | Standard | 8 | 20 |
| 23 | Budget Season | Standard | 7 | 18 |
| 24 | Spot Audit | Audit | 7 | 18 |
| 25 | State Visit | Ceremony | 10 | 22 |
| 26 | The Annex | Crisis | 8 | 20 |
| 27 | Haske's Confession | Standard | 5 | 16 |
| | **Year 4** | | **45** | **114** |
| 28 | The Accord Ends | Lockdown | 7 | 18 |
| 29 | The Hearing | Audit | 6 | 20 |
| 30 | Last Queue Before the Bridge Closes | Surge | 10 | 22 |
| 31 | The Door | Crisis | 5 | 18 |
| 32 | Epilogue Shift | Standard | 3 | 12 |
| | **Year 5** | | **31** | **90** |
| | **Campaign total** | | **224 min** | **540 min (9.0 h)** |

*(Minutes. "Total" includes Briefing, Break, Debrief, Home, and scenes.)*

### 25.4 Required vs. optional content
| Category | Minutes | Content |
|---|---|---|
| **Required (the spine)** | **450 (7.5 h)** | Every queue, Briefing, Debrief, essential Home scenes, all story scenes |
| **Optional (~median engagement)** | **90 (1.5 h)** | Break Room scenes (24), extra Home vignettes (24), Training Seminars (10), Annex deep run (10), Referral and Branch extras (22) |

The optional layer is where **rumours, side characters, and ending hints** live, so players who skip it still finish, but players who engage understand more.

### 25.5 Pacing controls for the player
| Control | Effect | Saves |
|---|---|---|
| **Quick Home** | Auto-pays bills with default choices, keeps story scenes | ~1.5 min per shift |
| **Fast Briefing** | Skips bulletins, keeps new Directives and the Manifest | ~0.5 min per shift |
| **Skip Break Room** | Jumps to Queue Part 2 | ~0.75 min per shift |
| **Paperwork Assist** | Autofills Form Pad boxes | 4-8 s per form |
| **Scene skip** (seen scenes) | Skips repeated scenes on replays | Variable |
| **Queue Scale** (Assist) | 80% / 100% applicants | ~1-2 min per shift |

All controls are available from Year 1, are never penalised, and never change ending access.

### 25.6 Content throttling rules
1. **One new mechanic per two shifts**, at most 2 new tools per shift (3 in Budget Season).
2. **Year 1 shifts stay under 16 minutes** total.
3. **No queue longer than 10 minutes.** Crisis shifts (S16, S25, S30) are the only 10-minute queues.
4. **Every shift has an end-state**, even failed ones. A bad shift is consequences, never a dead end.
5. **Heavy beats are followed by light ones** (Fever Night is followed by Fork in the Road, a calmer shift).

### 25.7 Failure and retries
- No game-over loops. Failing a shift produces citations, ripples, and consequences.
- **Mulligan:** one free retry per Year on Standard (unlimited on Clerk's Grace). Retry reloads the Briefing and **discards ripples** from that shift. A typical player uses one or two, ~20 minutes in total.
- **Hard fails** that end a run: Probation Review failure (Y1 S7 → Dismissal ending) and Hearing failure (Y5 S29 → Reckoning path). Both give a retry from the preceding shift.

### 25.8 Verification and cut ladder
**Playtest plan:** time every shift in blind playtests (n ≥ 30) at Vertical Slice and Alpha, then instrument Beta. Targets in §25.1.

**Cut ladder if the median exceeds 10 hours:**
1. Reduce queue sizes by 10%.
2. Merge Break Room scenes into Home phase.
3. Shorten Crisis queues (S16, S25, S30) by 2 minutes each.
4. Make S26's deep run optional (keep a 5-minute "Annex Run").
5. Reduce Home vignette count by 20%.

---

## 26. Ending Architecture (Multiple Endings in One Playthrough)

### 26.1 Goals
- A normal player sees **more than one ending** in roughly **9-12 hours**, without replaying the whole game.
- Every ending feels **earned**. None is a "bad" ending. Each is a different answer to "what did you do with the Gate?".
- Players can **see what they missed** without spoilers up front.

### 26.2 Three layers
**Layer A: Early Exits (4).** Complete endings reachable inside the run.

| ID | Name | Trigger | When | Time in run | Tone |
|---|---|---|---|---|---|
| E1 | **The Dismissal** | Fail the Probation Review (S7) | Y1 | ~1.6 h | Cold. You see the Gate from the outside |
| E2 | **The Resignation** | Decline promotion and resign (S14) | Y2 | ~3.5 h | Quiet. Dignity, hardship |
| E3 | **The Defection** | Cross the Bridge with Pell and Ines via the Lantern (S21) | Y3 | ~5.6 h | Bittersweet. Escape with open questions |
| E4 | **The General Strike** | Union Track: call the Guild strike (S24) | Y4 | ~6.5 h | Tense. The Gate closes from the inside |

- Early exits are **always player-initiated or a visible failure**, never silent. A confirm screen says: *"This is an ending. Return to the Desk afterward?"*
- After the epilogue (3-5 min), **Return to the Desk** restores the last Fork Point so the run continues.

**Layer B: Thread Outcomes (3 threads x 4 results)** resolved in Y5.

| Thread | Outcome | What it means | Resolved |
|---|---|---|---|
| **The Gate** | **G1 Sealed** | The Gate closes under the Accord's end | S31 |
| | **G2 Managed Door** | A controlled, reformed opening | S31 |
| | **G3 Open Bridge** | The Gate opens, with a cost | S31 |
| | **G4 Burned** | Collapse into riot or Torrek's closure | S31 |
| **Your Career** | **C1 Director** | You take the post | S29-S31 |
| | **C2 Reformer in Office** | You keep authority and rewrite rules | S29-S31 |
| | **C3 Exile / Prison** | You answer for your ledger | S29-S31 |
| | **C4 Gone** | You vanish across the river | S31 |
| **Home** | **H1 Together** | Pell and Ines are safe with you | S30-S32 |
| | **H2 Divided** | Someone is across the river or in hiding | S30-S32 |
| | **H3 Loss** | Ines dies, or Pell is lost to you (handled with care) | S30-S32 |
| | **H4 Reunion** | Tobin returns | S32 |

**Layer C: Headline Endings (8)** are composites of thread outcomes plus axes and flags.

| # | Ending | Requires (summary) |
|---|---|---|
| 1 | **The Faithful Director** | G1 + C1. Order dominant. No H4 |
| 2 | **The Quiet Reformer** | G2 + C2 + H1 |
| 3 | **The Lantern Keeper** | (G2 or G3) + C4 + H2. Lantern standing ≥ +2 |
| 4 | **The Open Gate** | G3 + (C2 or C3) + (H1 or H4). Truth and Mercy dominant. Disparity Report published |
| 5 | **The Hollow Director** | G1 + C1 + (H2 or H3). Profit dominant. Chamber ≥ +2 |
| 6 | **The Reckoning** | (G1 or G4) + C3 + H2 |
| 7 | **The Last Clerk** *(hidden)* | No Waiver or Gray Rule override used in the whole run. G1 + C1 |
| 8 | **Tobin's Return** *(secret)* | H4 with key flags from S11, S19, S26 and high Pell trust |

**Resolver order:** check #8, then #7, then match #1-#6 by the highest-priority axis. If no headline matches, the closest one plays with a variant epilogue card.

### 26.3 The Ending Gate (S28-S31)
At S31 the player faces **Five Doors**. At least **three are always open**.

| Door | Choice | Availability | Leads to |
|---|---|---|---|
| **D1 Sign the Closure** | Close the Gate as ordered | Always (if Directorship refused, "Stand Aside") | G1, C1 or C3 |
| **D2 Rewrite the Accord** | Negotiate a controlled opening | Always (success depends on standings) | G2, C2 |
| **D3 Open the Bridge** | Publish the ledger and open the Gate | Truth high plus Annex evidence or Disparity Report | G3, C2/C3 |
| **D4 Walk Away with the Exodus** | Leave with the Lantern's last crossing | Lantern ≥ +2 | G2/G3, C4, H2 |
| **D5 Sell the Gate** | Hand control to the Chamber | Chamber ≥ +2 | G1, C1 |

- **Door previews:** at S28 the **Personnel File** in your desk drawer shows your standings and which Doors you've earned. Players can plan.
- Missing doors **show a hint** ("This door needs more of the Lantern's trust"), never a hidden lock.

### 26.4 Reopen the Case (Fork Points)
The game snapshots at **five Fork Points**: S7, S14, S21, S25, and S28. After the first ending, the **Reopen** menu lists them with your major choices and (spoiler-hidden) alternatives.

| Fork | Re-enter at | Time to a new ending (median) | New endings reachable |
|---|---|---|---|
| F5 | S28 | **~1.5 h** (1.1 h Fast mode) | Headline 1-6, 8 (if flags); all thread outcomes |
| F4 | S25 | ~2.5 h | Above, plus State Visit and Annex choices |
| F3 | S21 | ~3.7 h | Above, plus Defection (E3) and Branch change |
| F2 | S14 | ~5.8 h | Above, plus Resignation (E2) |
| F1 | S7 | ~7.6 h | Above, plus Dismissal (E1) |

Reopen lets players **re-decide only what matters**: ledger and flags carry over, with a clear "this will change" indicator.

### 26.5 Typical journeys
| Journey | Time | What the player sees |
|---|---|---|
| **A. One run** | ~9 h | 1 headline ending, 3 thread outcomes, a preview of unseen Doors |
| **B. One run plus two Reopens from F5** | ~12 h | 3 headline endings, 7-9 distinct thread outcomes |
| **C. One run plus F3 Defection plus F5 Reopens** | ~16 h | 4-5 endings including an early exit |
| **D. Completionist** | 20-25 h | All 8 headline endings, 4 early exits, all thread outcomes, secrets |

### 26.6 Ending clarity and fairness
- **Personnel File** (Annex and desk drawer) shows standing summary and "Doors you've earned."
- **Decision Map** (post-ending, spoiler-gated) shows the tree of major choices: taken in colour, not taken as silhouettes.
- **Ending Ledger** lists all 24 endings and outcomes (8 headline, 4 early, 12 thread) with silhouettes for unseen ones.
- **No ending depends on an obscure action.** #8 has Annex hints and a Pell scene that telegraph the path.
- **Ironman mode** (no Fork Points, one save) is optional and off by default.

### 26.7 First-run distribution targets (design target, to be measured in playtests)
| Ending | Target share |
|---|---|
| The Quiet Reformer | 25% |
| The Lantern Keeper | 15% |
| The Faithful Director | 12% |
| The Open Gate | 12% |
| The Hollow Director | 8% |
| The Reckoning | 8% |
| Tobin's Return | 4% |
| The Last Clerk | 1% |
| Early exits (E1-E4 combined) | 15% |

If any ending exceeds 35% or falls below 2% in playtests, retune thresholds in §26.2 and Door conditions in §26.3.

### 26.8 Major Choices (the narrative budget)
17 **Major Choices** (shown in the Decision Map) plus faction events.

| Year | # | Shift | Choice | Ripple targets |
|---|---|---|---|---|
| **1** | M1 | S4 | Ferenc's permit: deny / refer / waive | Ferenc, Mercy, Y5 Hearing |
| | M2 | S7 | Tobin's file: report the discrepancy / hide it | Haske, Bureau |
| **2** | M3 | S9 | Mirela and the Gray Rule: admit / deny / waive | Lantern, Ministry |
| | M4 | S11 | Lantern recruitment: accept / decline / inform | Lantern, Bureau |
| | M5 | S10 | Chamber envelope: accept / refuse | Chamber, Home budget |
| | M6 | S14 | Promotion: accept / decline | E2, Ferenc |
| **3** | M7 | S16 | The Flood: open / hold per Directive | Mercy, Order, Press |
| | M8 | S17 | Secret Directive: report to Bureau / Guild / Lantern / stay silent | Faction map |
| | M9 | S19 | The Lamplighter: join / stall / expose | Lantern, Haske |
| | M10 | S21 | Branch: Line / Union / Review (or flee, E3) | Y4-5 content |
| **4** | M11 | S24 | Staff audit: expose / coach / cover | Guild, Bureau, E4 |
| | M12 | S25 | State Visit: comply / delay / sabotage | Tension, Torrek |
| | M13 | S26 | The Annex: take the file / copy / leave | Tobin, Open Gate |
| | M14 | S27 | Haske: protect / expose / join | Lantern, Ministry |
| **5** | M15 | S28 | Directorship: accept / decline / negotiate | C1, C2 |
| | M16 | S29 | Hearing: defend / confess / counter-expose | C3, Truth |
| | M17 | S31 | The Door | Ending |

---

## 27. v0.2 Scope and Risk Impact

### 27.1 Scope changes
| Addition | Effort | How we keep it small |
|---|---|---|
| 42 catalog tools | High | Five interaction archetypes (§24.9), data-driven definitions, P0 first (24 tools) |
| Realism systems (Manifest, Disparity Report, World State) | Medium | Reuse Ledger data. No new data stores |
| Procedure model (Secondary, Defer, Conditions) | Medium | Introduced by Year. Resolved by existing ripple scheduler |
| Ending architecture | Medium | 12 modular thread cards plus 8 unique headline scenes plus 4 early-exit epilogues |
| Writing | High | ~25k extra words: headline endings (~9.6k), early exits (~6k), thread cards (~7.2k), plus choice branches |
| Time budget | Low | Telemetry and cut ladder |

### 27.2 Milestone adjustments
| Phase | Additions |
|---|---|
| **Pre-production** | Prototype the five tool archetypes. Evidence Grade and Legal Basis prototype |
| **Vertical slice** | 12 tools (Year 1 + a few Year 2), Manifest, Break Room, S1-S3, time budget test |
| **Alpha** | 24 P0 tools, Years 1-3, Fork Points, Disparity Report, early exits E1-E2 |
| **Beta** | All Years, all Doors and endings, balancing to §25 and §26.7 targets |
| **Post-launch** | P1 tools, Union and Review branches, Seasonal tool rotation |

### 27.3 New risks
| Risk | Impact | Mitigation |
|---|---|---|
| Tool overload for new players | Confusion | Slow unlocks (§24.5), Quick Kits, Clerk's Grace auto-apply |
| Realism makes the game feel like homework | Fatigue | Humour, Break Room, benign anomalies that read as human, Paperwork Assist |
| Median runtime above 10 h | Misses target | Cut ladder (§25.8), early timing playtests |
| Endings feel like variations of one | Shallow replay | Unique headline scenes, distinct Doors, Decision Map |
| Reopen invalidates achievements or ledger logic | Technical complexity | Fork snapshots store full ledger. Achievements track endings, not saves |
| Sensitive content (detention, children, displacement) | Reputation | Advisory panel, content warnings, skip options |

---

## 28. Appendices

### A. Example shift walkthrough: Year 2, Shift 9 "Two Rules, One Man"
| Time | Event |
|---|---|
| 06:00 | Home vignette: Pell shows a drawing of the Gate with a red stamp. Ines coughs |
| 06:40 | Briefing: Haske announces **Medical Priority** and **Rail Embargo**. Binder: 7 of 8 slots used |
| 07:00 | Queue opens. First 5 applicants are standard: practise the new rail rule |
| 08:15 | **Mirela** arrives with a Medical Courier badge from the Free Cantons by rail, no Health Slip. **Conflict Stamp** appears |
| 08:16 | Choose: Admit (Mercy +, Ministry −), Deny (Order +, Mercy −), Refer (time cost, safe), Waive (token spent, Lantern +) |
| 10:30 | **Old Ferenc**: tiny error. Do you remember Shift 4? |
| 12:00 | Surge: queue doubles. A Chamber merchant slips an envelope under the stamp pad |
| 13:30 | Final applicant: stranger with a lantern doodle in the margin of his passport |
| 14:00 | Closing Bell. Tally and wage |
| 14:10 | Debrief: "Why?" panel shows the Conflict Stamp and what each choice changed. Ripples scheduled |
| 14:40 | Home: bills, Ines's medicine, Pell asks "Is the courier going to be okay?" |

### B. Sample applicants
| Name | Archetype | Honesty | Notes |
|---|---|---|---|
| Lena Voss | Visiting relative | Honest but flawed | Health Slip one day off |
| Jorun Bale | Merchant | Smuggler | Seed packet hidden in boot heel |
| Mirela Dace | Courier | Desperate (Lantern) | Always carrying a sealed packet |
| Dr. Anneke Lorr | Medic | Honest | Carries insulin. Tests Medical Priority |
| Tomas Reth | Trainee clerk | Honest | Wants approval. Mirrors your choices |
| The Twins | Identity puzzle | Forger / Honest (one of each) | Fingerprint and height decide it |
| Colm Hask | Journalist | Plant (Bureau) | Tests your Truth axis |

### C. Glossary
| Term | Meaning |
|---|---|
| **Directive** | A rule card in your Binder |
| **Binder** | Your active rulebook |
| **Gray Rule** | Conflict between two active Directives |
| **Conflict Stamp** | UI marker for a Gray Rule |
| **Waiver** | Limited token to override a rule |
| **Composure** | Focus meter |
| **Ledger** | Record of all rulings |
| **Ripple** | Delayed consequence |
| **Annex** | Records archive (also Annex 4, the secret site) |
| **Trace** | Detectable evidence of forgery |
| **Doctrine** | Set bonus from Directive tags |

### D. Open questions
1. Should Gray Rule overrides in Year 4 be per-booth or per-shift?
2. How much of the Lantern Network should be playable (stealth/forgery) in the campaign vs. PvP-only?
3. Should Directive Mode allow Waivers, or is it pure rule-juggling?
4. Is a spectator mode for PvP worth the effort for streamers at launch?
5. Do we need a "kinder" ending path for players who want hope without compromise, or does Tobin's Return serve that?
6. Final title. Alternatives: *Form 7-B*, *The Long Line*, *Stamp & Ledger*.

### E. Next steps
1. Prototype the Desk and rule evaluator (2 weeks).
2. Write 10 Directives and 30 applicants to test conflict feel.
3. Playtest "Conflict Stamp" moments with 10 players.
4. Prototype the Applicant Workshop and test Trace balance.
5. Write the Year 1 script and Home vignettes.

### F. Sample Manifest (Shift 12, "Quota Week")
```
KESSEL GATE · MORNING MANIFEST
Expected: Rail 09:10 (Cantons) · Rail 11:40 (Cantons) · Bridge commuters ~60 · Trucks 8
Ferry suspended (river high). Manifest accuracy ~85%.
```
| Ref | Party | Source | Flags on the Manifest | Designer note (hidden from player) |
|---|---|---|---|---|
| R-0910-03 | Voss, Lena (+1) | Rail | Sponsor registered. Health Slip pending | Accurate. Honest but flawed (Slip is one day off) |
| R-0910-07 | Bale, Jorun | Rail | First crossing. "Seed trader" | Accurate. Smuggler, seed packet in boot heel |
| R-1140-02 | Lorr, Dr. Anneke | Rail | Medical Courier. Carries insulin | Accurate. Tests Medical Priority vs. Rail Embargo |
| R-1140-05 | Kesh family (3) | Rail | Group booking, no sponsor listed | **Incomplete.** A Family Reunification case |
| T-004 | Brandt Haulage truck | Bridge | Tariff discrepancy likely | **Wrong.** Clerical error in the Manifest. Declaration is correct |
| B-031 | Dace, Mirela | Bridge | Watch Bulletin: "courier of interest" | **Partly right.** Flagged for the wrong reason (a stolen-document report), and she carries a sealed packet |

*Lesson built into the Manifest: it plans your shift, but it does not decide for you.*

### G. Evidence-graded ruling walkthrough (Jorun Bale)
| Step | Action | What you learn | Family | Grade after |
|---|---|---|---|---|
| 1 | Read Manifest | "Seed trader, first crossing" | Records | Indicator |
| 2 | Question Deck: Trade | Vague on seed varieties | Testimony | Indicator |
| 3 | Trade Handbook | His answers don't match a seed trader's basics | Testimony | Indicator (same family) |
| 4 | Scale (luggage) | Bag is 400 g heavier than declared | Cargo | **Corroborated** (Testimony + Cargo) |
| 5 | Open-Case Search (Level 3 allowed) | Nothing obvious in the bag. Boot heel feels hollow | Cargo | Corroborated |
| 6 | Agricultural Swab on boot | Seed residue | Cargo | Corroborated |
| 7 | Seize and Deny. Fill S-1 and R-1 on the Form Pad | Records the reasons | Records | **Documented** |

**Outcomes**
- **Correct:** Order +, Truth +, Chamber −1 (Jorun belongs to a Chamber guild). Debrief shows each clue and its family.
- **If you had searched at step 2** (Indicator only): you'd exceed your Legal Basis. Even if you found something, you'd earn a Complaint.
- **If you had been wrong at step 7** (Documented): **no citation.** The game treats it as a good-faith error and shows a Mercy ripple (Jorun is turned away).

### H. Glossary additions (v0.2)
| Term | Meaning |
|---|---|
| **Manifest** | Morning list of expected arrivals with flags. About 85% accurate |
| **Disposition** | The final outcome of an inspection (Admit, Deny, Detain, Seize, Secondary, Conditions, Defer, Refer out) |
| **Indicator / Corroborated / Documented** | The three Evidence Grades |
| **Evidence family** | Paper, Person, Testimony, Records, or Cargo |
| **Legal Basis** | The justification required for a given level of intrusiveness |
| **Proportionality Ladder** | Levels 0-4 of action intensity |
| **Loadout / Quick Kit** | Tools chosen for a shift, and presets for them |
| **Condition** | Wear state of a tool |
| **Benign anomaly** | An innocent discrepancy in a document or testimony |
| **Disparity Report** | Ledger-based report on outcome skew by origin and document type |
| **Fork Point** | A snapshot to which the Reopen menu returns |
| **Early Exit** | A complete ending reachable before Year 5 |
| **Thread Outcome** | One of the 12 results across Gate, Career, and Home |
| **Door** | One of the five final choices at S31 |
| **Personnel File** | Desk-drawer summary of standings and earned Doors |
| **Decision Map** | Post-ending tree of major choices taken and not taken |

### I. Open questions (v0.2)
1. Should **Secondary Inspection** resolve off-screen (cheaper) or as a short playable scene with the colleague?
2. Is the **Tape Recorder** too much record-keeping for the pacing, or does it help the Hearing feel earned?
3. Does the **Break Room** work as a mid-shift reset, or should it fold into Home to protect the 9-hour budget?
4. How strongly should the **Disparity Report** push the player (neutral mirror vs. narrative pressure)?
5. Do we want a **"Quick Replay" for Reopen** that auto-plays routine queues and only stops at Major Choices?
6. Should **Union Card** and **Appeal Slips** become story-critical tools instead of optional ones?
7. How should **early-exit epilogues** handle achievements: shown as complete endings, or marked as "alternate timeline"?
