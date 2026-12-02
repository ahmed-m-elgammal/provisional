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
  `Session` (one shift), `Ledger` (append-only JSON lines), `Store` (saves), `Cal`, `DB`,
  `Look` (the 10^4 people index), `Dialogue` (what applicants say and how they react).
- `ui/` screens built in code from flat shapes and fonts: lobby, settings, career, briefing, desk, debrief, ending, plus
  `Portrait` (layered face, five moods), `Poster` (backdrops), `DeskProps`, `DocView` (documents).
- `assets/fonts` Bebas Neue and Courier Prime (SIL OFL, licences included). `assets/shaders/grain.gdshader` print grain.
- `tests/run_tests.gd` headless tests. `tools/shots.gd` screenshots of every screen. `tools/sheet.gd` portrait contact
  sheets (one person in five moods, twenty random looks, every part option) into `build/sheets`.

## People
A person is an index into 10^4 looks: face, hair, glasses and body are four base-10 digits, so `Look.decode(i)` is four
divisions and a modulo, no tables and no generation. On top of that sit independent slots for hat, eyes, brows, skin tone,
hair colour and age, plus a mood (neutral, worried, scared, sad, happy). `Portrait` draws the person from about 90 flat
shapes: jaw and chin from the face slot, a shadow plane with halftone, an ink contour and an off-register red plate.

Mood is generated from the case, not from the face: a nervous applicant is 65% likely to be the one breaking a rule and
25% likely when honest, so a scared face is a tell but never proof. `Dialogue` answers three questions (why, how long,
anything to declare) from the truth record and the mood, and gives a reaction line per ruling. Answers never carry
information the documents do not already hold, so the puzzle stays in the paperwork.

## Tutorial, home and consequences
The first shift carries a short tutorial (open the rulebook, compare the documents, ask, rule) driven by
`data/tutorial.json`. After each shift's first completion, `Home.apply` in `core/home.gd` moves the wage into the
household balance and deducts that shift's expenses from `data/home.json`; going below zero flags the career as in
debt. Honest people denied or detained are recorded as marks on the career, and the next briefing names what came of
it (`ui/briefing.gd`). All of it lands in the append-only ledger.

## Adding a rule
Add an entry to `data/directives.json`, a case in `Evaluator._fire`, an injector in `Gen.build`, and list its id in a shift in
`data/shifts.json`. The tests then check that every generated case has exactly one correct ruling.

## Run
```
godot --headless --path . --import
godot --headless --path . -s tests/run_tests.gd          # tests
godot --path .                                           # play
xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/shots.gd   # screenshots into build/shots
xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/sheet.gd   # portrait sheets into build/sheets
```

## Web build (play on a phone browser)
Actions -> `web-pages` -> Run workflow (manual only). It runs the tests, exports the Web build and deploys it to GitHub Pages.
Repo Settings -> Pages must use "GitHub Actions" as the source.

## Not done yet
Audio, the Regulation Deck, home life, management, more tools and endings, iOS/Android export pipelines, tests on a real
phone, and real drawn or generated art for the faces (the current faces are flat vector shapes). See `docs/ANALYSIS.md`.
