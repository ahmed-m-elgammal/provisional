# Provisional - bot playtest report

60 careers x 7 styles x 12 shifts. Desk economics modeled: patience 45s per applicant (x0.6 in a rush twist), search +8s, ask +5s, booklet +2s, over budget = walk-out. Scoring is the real Session.

## Overall

| style | accuracy | walk-outs | searches | warnings | citations | debts | endings (G/M/B) |
|---|---|---|---|---|---|---|---|
| perfect | 100.0% | 0 | 6240 | 0 | 0 | 0 | 60/0/0 |
| careful | 98.3% | 0 | 6240 | 152 | 12 | 0 | 60/0/0 |
| always_search | 97.0% | 0 | 6240 | 255 | 27 | 0 | 60/0/0 |
| casual | 88.5% | 0 | 3133 | 812 | 334 | 7 | 56/4/0 |
| rushed | 77.5% | 0 | 0 | 1129 | 1095 | 290 | 0/60/0 |
| never_search | 86.6% | 0 | 0 | 817 | 553 | 13 | 43/17/0 |
| mood_follower | 42.6% | 0 | 0 | 1421 | 4130 | 698 | 0/0/60 |

## Accuracy by shift

| shift | perfect | careful | always_search | casual | rushed | never_search | mood_follower |
|---|---|---|---|---|---|---|---|
| 1 | 100 | 99 | 98 | 95 | 85 | 95 | 63 |
| 2 | 100 | 99 | 97 | 93 | 85 | 96 | 50 |
| 3 | 100 | 98 | 97 | 91 | 84 | 93 | 41 |
| 4 | 100 | 98 | 97 | 94 | 86 | 96 | 44 |
| 5 | 100 | 99 | 97 | 91 | 85 | 96 | 42 |
| 6 | 100 | 98 | 97 | 90 | 78 | 88 | 41 |
| 7 | 100 | 98 | 97 | 89 | 82 | 90 | 44 |
| 8 | 100 | 98 | 97 | 84 | 68 | 75 | 34 |
| 9 | 100 | 98 | 97 | 85 | 70 | 81 | 39 |
| 10 | 100 | 99 | 98 | 84 | 70 | 78 | 40 |
| 11 | 100 | 98 | 97 | 81 | 69 | 77 | 36 |
| 12 | 100 | 98 | 97 | 85 | 68 | 76 | 37 |

## Twist shifts vs plain shifts (accuracy)

| style | twist | plain |
|---|---|---|
| perfect | 100.0% | 100.0% |
| careful | 98.3% | 98.3% |
| always_search | 97.0% | 97.0% |
| casual | 90.1% | 86.9% |
| rushed | 80.9% | 74.1% |
| never_search | 90.2% | 83.1% |
| mood_follower | 43.3% | 41.8% |

## Most-missed cases by intended rule (all non-perfect styles)

- honest: 2273
- D15: 1152
- D18: 911
- D16: 838
- D04: 567
- D02: 496
- D01: 475
- D05: 458
- D03: 421
- D17: 406
- D06: 374
- D10: 370
- D07: 342
- D09: 341
- D08: 334
- D19: 327
- D11: 272
- D12: 189
- D13: 101
- D14: 52
- D20: 38

