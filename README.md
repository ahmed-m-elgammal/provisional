# Provisional

Border-checkpoint rule puzzle. You are a clerk at Kessel Bridge. The rulebook changes every shift.
Godot 4.7.2, GL Compatibility renderer, mobile-first landscape (1280x720, scales to any phone).

This repo holds the first playable slice: lobby, settings, career, and Year 1 shifts 1 to 3.
No multiplayer. Design source: `docs/gdd/GDD.md` (v0.2).

## Screen order
Lobby -> Career (new / continue, pick a shift) -> Briefing (new rules) -> Desk -> Debrief -> (Ending after shift 3) -> Career.
Settings is reachable from the lobby: applicant patience, document text size, print grain, erase career.

## Structure (modular, data driven)
- `data/` all content as JSON: directives (rules), shifts, world (names, purposes, the recurring character), UI strings.
- `core/` game logic, no UI: `Gen` (applicant generator), `Evaluator` (deterministic rule check), `Validator` (fairness check),
  `Session` (one shift), `Ledger` (append-only JSON lines), `Store` (saves), `Cal`, `DB`.
- `ui/` screens built in code from flat shapes and fonts: lobby, settings, career, briefing, desk, debrief, ending, plus
  `Portrait` (modular face parts), `Poster` (backdrops), `DocView` (documents).
- `assets/fonts` Bebas Neue and Courier Prime (SIL OFL, licences included). `assets/shaders/grain.gdshader` print grain.
- `tests/run_tests.gd` headless tests. `tools/shots.gd` screenshots of every screen.

## Adding a rule
Add an entry to `data/directives.json`, a case in `Evaluator._fire`, an injector in `Gen.build`, and list its id in a shift in
`data/shifts.json`. The tests then check that every generated case has exactly one correct ruling.

## Run
```
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd          # tests
godot --path .                                           # play
xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/shots.gd   # screenshots into build/shots
```

## Web build (play on a phone browser)
Actions -> `web-pages` -> Run workflow (manual only). It runs the tests, exports the Web build and deploys it to GitHub Pages.
Repo Settings -> Pages must use "GitHub Actions" as the source.

## Not done yet
Audio, the Regulation Deck, interrogation, home life, management, more tools and endings, iOS/Android export pipelines,
tests on a real phone. See `docs/ANALYSIS.md`.
