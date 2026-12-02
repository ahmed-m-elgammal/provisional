# Provisional - bot playtest report

60 careers x 7 styles x 12 shifts. Desk economics modeled: patience 45s per applicant (x0.6 in a rush twist), search +8s, ask +5s, over budget = walk-out. Scoring is the real Session.

## Overall

| style | accuracy | walk-outs | searches | warnings | citations | debts | endings (G/M/B) |
|---|---|---|---|---|---|---|---|
| perfect | 100.0% | 0 | 6240 | 0 | 0 | 0 | 60/0/0 |
| careful | 98.1% | 0 | 6240 | 169 | 11 | 0 | 60/0/0 |
| always_search | 96.9% | 0 | 6240 | 274 | 25 | 0 | 60/0/0 |
| casual | 87.5% | 0 | 3111 | 843 | 394 | 4 | 47/13/0 |
| rushed | 77.4% | 0 | 0 | 1141 | 1106 | 287 | 0/60/0 |
| never_search | 86.2% | 0 | 0 | 848 | 569 | 6 | 41/19/0 |
| mood_follower | 43.0% | 0 | 0 | 1421 | 4099 | 690 | 0/0/60 |

## Accuracy by shift

| shift | perfect | careful | always_search | casual | rushed | never_search | mood_follower |
|---|---|---|---|---|---|---|---|
| 1 | 100 | 99 | 98 | 92 | 88 | 95 | 65 |
| 2 | 100 | 98 | 97 | 92 | 84 | 94 | 51 |
| 3 | 100 | 97 | 97 | 92 | 85 | 95 | 42 |
| 4 | 100 | 99 | 97 | 92 | 88 | 95 | 45 |
| 5 | 100 | 99 | 97 | 93 | 84 | 96 | 41 |
| 6 | 100 | 99 | 96 | 88 | 78 | 86 | 39 |
| 7 | 100 | 98 | 97 | 86 | 78 | 87 | 44 |
| 8 | 100 | 98 | 97 | 82 | 71 | 78 | 34 |
| 9 | 100 | 98 | 96 | 84 | 71 | 81 | 38 |
| 10 | 100 | 98 | 97 | 83 | 70 | 77 | 40 |
| 11 | 100 | 98 | 97 | 83 | 67 | 76 | 40 |
| 12 | 100 | 98 | 98 | 82 | 66 | 73 | 37 |

## Twist shifts vs plain shifts (accuracy)

| style | twist | plain |
|---|---|---|
| perfect | 100.0% | 100.0% |
| careful | 98.1% | 98.2% |
| always_search | 96.7% | 97.0% |
| casual | 88.9% | 86.2% |
| rushed | 80.3% | 74.6% |
| never_search | 89.2% | 83.2% |
| mood_follower | 43.4% | 42.5% |

## Most-missed cases by intended rule (all non-perfect styles)

- honest: 2313
- D15: 1376
- D18: 895
- D16: 769
- D04: 571
- D02: 562
- D01: 501
- D17: 453
- D03: 435
- D05: 428
- D06: 413
- D07: 367
- D09: 364
- D08: 361
- D10: 357
- D11: 312
- D12: 203
- D13: 144
- D14: 76

