# Simulator Validation (MARS 4.5 vs. QtSpim 9.1.24)

## Scope & Controls
- **Reference controls:** All **30 / 30** adapted controls passed in QtSpim 9.1.24 (unmodified MARS data syntax failed 30 / 30).
- **Coverage boundary:** QtSpim 9.1.24 executed **ordinary cases (`O3`) only**. The remaining **264 / 267 (98.9%)** positions (`E8` + `R256`) ran in **MARS 4.5 only**.
- **CLI cross-check:** Fresh command-line JVM runs reproduced 438 distinct `(slot, position)` MARS checks (439 rows in `Source_Code/results/cli.csv`).

## API Cross-Simulator Outcomes (1,347 Slots; 1,248 Unique Programs)

| Metric | Count | Notes |
|---|---:|---|
| QtSpim `pass` | 851 | Ordinary cases passed |
| QtSpim `failed_test` | 307 | Returned 3 words, wrong value or mask |
| QtSpim `parse_error` | 117 | Rejected by QtSpim parser |
| QtSpim `runtime_error` | 49 | Runtime trap/exception |
| QtSpim `timed_out` | 23 | Timeout in QtSpim (never reclassified as pass) |
| **Comparable triples** | **1,144** | Both simulators returned 3 numerical outputs |
| **Exact matches** | **1,137 (99.39%)** | **843** shared passes + **294** shared failures |
| **Value differences** | **7 (6 unique)** | All undefined reads (5 OOB array + 1 uninit `lb`) |
| **Uncompared** | **203** | Includes **46 parse asymmetries** (28 MARS-only, 18 QtSpim-only) |

### Key Takeaway
> **Two simulators can agree on the same wrong answer.** Exact agreement (99.39%) includes 294 shared failures and excludes 203 uncompared slots containing parse asymmetries, step-limit vs. exception divergences, and `envp` leaking into `$a2` (`Q8192_P3_R01`).

### All 7 Value-Difference Slots
- `Cohere_V6_R03`, `Cohere_V6_R04`, `Cohere_V6_R09` (OOB array read: QtSpim `21` vs. MARS `17`, expected `17`)
- `Q4096_P6_R09` (OOB array read: QtSpim `31` vs. MARS `19`, expected `36`)
- `Q4096_R6_R09`, `Qoff_R6_R10` (OOB array read: QtSpim `3` vs. MARS `7`, expected `0`)
- `Gemini_L2_R04` (uninitialized stack byte via `lb`: QtSpim `56` vs. MARS `0`, expected `0`)

One recorded QtSpim UI hang (`P2_7f5b7daab164`) resolved when disabling `ShowUserStackSeg=false`.
