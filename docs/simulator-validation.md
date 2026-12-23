# Simulator Validation (MARS 4.5 vs. QtSpim 9.1.24)

## 1. Ordinary-Case Check (`O3`, `Source_Code/results/qt_api.csv`)
- **Reference controls:** All **30 / 30** adapted controls passed in QtSpim 9.1.24.
- **API ordinary checks (`1,347` slots):**
  - **1,144** comparable triples (both simulators returned 3 numerical words)
  - **1,137 exact matches (99.39%)**: **843** shared passes + **294** shared failures (agreement alone does not prove correctness)
  - **46** parse-asymmetry slots
  - **7** value-divergence slots (6 unique programs)

## 2. Extended Verification (`E8 + R256`, `Extension/results/`)
- **Reference controls (`qtspim_e8_r256_controls.csv`):** **30 / 30** tasks matched across **7,920 / 7,920** positions (264 each, 0 disagreements).
- **Unique API programs (`780` programs / `843` slots; `qtspim_e8_r256_summary.csv`):**
  - Planned positions: **205,920**
  - Completed positions: **204,128 (99.13%)** — `1,792` not run (never counted as agreements)
  - Exact matches: **197,784** (`198,518` comparable-word denominator → **99.6303%** word agreement)
  - Both exception (`X`): **5,518**
  - Both timeout/step-limit (`L`): **12**
  - **Observed disagreements (`qtspim_e8_r256_disagreements.csv`): `814 = 734 + 74 + 6`**
    - `734` `value_difference`
    - `74` `qtspim_exception_vs_mars_L`
    - `6` other MARS `L` vs. QtSpim return values (`5` returning `0 0`, `1` returning `1 0`)
- **Causal explanation status:** *"814 observed disagreements; 781 explanations proposed, 33 verified."* Proposed explanations must not be presented as experimentally confirmed root causes.
