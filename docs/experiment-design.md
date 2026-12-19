# Experiment Design

## Test Bank Structure (267 Positions per Task)
- **`O3` (3 ordinary cases):** Typical textbook inputs representing basic functional checks.
- **`E8` (8 targeted cases):** Hand-crafted boundary inputs (`0`, `-1`, `INT_MIN`, `INT_MAX`, empty/singleton arrays, shift extremes, overflow boundaries).
- **`R256` (32 groups of 8 random cases):** Equal-budget random comparisons drawn from frozen seeds in `benchmark/fixtures.json`.

## Task Families & Post-Hoc Derived Difficulty Tiers
The 30 tasks are organized into 5 equal **content families** (6 each): `A`, `L`, `V`, `P`, `R`. For comparison against the Project 5 course brief, we also compute a *post-hoc* 3-tier difficulty mapping using tertiles of empirical API full-bank *pass@1* (not pre-registered):

| Derived Tier | Tasks (10 each) | GPT L/M/H | Gemini | Cohere | Q4096 | Q8192 | Qoff | API Mean |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Easy (8.6 avg ref. instr.) | `A3, A5, A6, L1, P1, P5, R1, R5, V1, V3` | 100.0% | 97.0% | 49.0% | 78.0% | 82.0% | 43.0% | **69.8%** |
| Medium (20.4 avg ref. instr.) | `L6, P2, P4, P6, R2, R3, R4, V2, V5, V6` | 100.0% | 77.0% | 17.0% | 28.0% | 54.0% | 24.0% | **40.0%** |
| Hard (14.0 avg ref. instr.) | `A1, A2, A4, L2, L3, L4, L5, P3, R6, V4` | 100.0% | 60.0% | 1.0% | 14.0% | 38.0% | 3.0% | **23.2%** |

![Full-Bank pass@1 by Configuration and Task Family](figures/04_model_x_family_heatmap.png)
