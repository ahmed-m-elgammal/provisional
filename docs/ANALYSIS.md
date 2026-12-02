# GDD analysis and decisions

Verdict: strong hook, buildable once cut to a slice. GDD v0.2 is sized for a team of about 14.

## Decisions taken
- Platform: mobile first, landscape. Mouse works for free. Steam later. Pricing model still open (paid vs free first chapter).
- Multiplayer (Counter, Dossier, Relay): cut. No server, no netcode.
- Engine: Godot 4.7.2 (released 18 Aug 2026), GL Compatibility so the Web build works.
- Data driven: rules, shifts, names and strings are JSON. One deterministic evaluator is shared by generator, validator and desk.
- Art: poster/risograph language (navy, cream, olive, one alarm red, halftone grain) with noir-cutout discipline:
  flat shapes, calm readable desk, busy poster art only in the window, lobby and ending screens.

## First slice (built)
Year 1 shifts 1 to 3, 3 document types, 10 directives, Binder / Stamp / Magnifier / Notes, Admit / Deny / Detain with reason code,
patience timer, warnings then citations, debrief that shows the missed clue, one recurring character (Lena Voss), append-only ledger.

## Open decisions
1. Mobile pricing: paid, or free first chapter plus unlock.
2. Content rating given detention and family-separation themes (GDD section 23).
3. App name and package id for store builds.
4. Next layer after the slice proves tense and fair: Directive draft deck, interrogation, home life.

## Risks
- Fairness of procedural cases: covered by the validator and tests, but fun still needs playtesting on a phone.
- Document readability on a small screen: documents are drag-around, text scales (settings), Magnifier for small print.
- Text volume and localisation: UI strings are in `data/strings.json`; rule text is in `data/directives.json`.
