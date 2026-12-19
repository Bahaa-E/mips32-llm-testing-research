# Dataset Documentation

## Primary Dataset Summary (2,400 Planned Slots)

| Subset | Planned | Received | Non-Empty | Extracted | Assembled | O3 Pass | O3+E8 Pass | Paired | All 267 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Chat batches (`GPT-6.3`) | 900 | 900 | 900 | 900 | 900 | 900 | 900 | 900 | 900 |
| Independent API calls | 1,500 | 1,498 | 1,388 | 1,347 | 1,240 | 871 | 681 | 771 | 665 |
| **Total** | **2,400** | **2,398** | **2,288** | **2,247** | **2,140** | **1,771** | **1,581** | **1,671** | **1,565** |

### Collection Exclusions (API Track)
- `2` uncertain timeouts (`Q4096_A1_R04`, `Q4096_P6_R05`)
- `141` token-limit terminations (`114` Q4096, `26` Q8192, `1` Qoff), **overlapping** with `110` empty responses (`88` Q4096, `22` Q8192) — do **not** double-count
- `6` ambiguous code fences, `4` invalid code fences
- `107` MARS 4.5 assembly rejections (`106` unique `(task, hash)` pairs)

## Key Data Files

| File | Rows / Size | Description |
|---|---:|---|
| `Source_Code/results/slots.csv` | 2,400 rows | Complete per-slot outcome matrix (`O3`, `E8`, `R256` strings, hashes, status) |
| `Source_Code/results/mars.tsv` | raw log | Per-subject MARS 4.5 outputs across 267 positions |
| `Source_Code/results/qt_api.csv` | 1,347 rows | QtSpim 9.1.24 ordinary-case results for all extractable API slots |
| `Source_Code/results/qt_asymmetry.csv` | 14 rows | Full cross-tabulation of QtSpim vs. MARS categories |
| `Source_Code/results/qt_differences.csv` | 7 rows | All 7 value-divergence slots (6 unique programs) |
| `Evidence/Bug_Taxonomy.csv` | 682 rows | Exhaustive defect taxonomy (29 audited, 0 unresolved, 311 secondary tags) |
| `Source_Code/results/delay_model.csv` | 30 rows | Static single-cycle body latencies for all 30 reference solutions |
| `Source_Code/results/dynamic_delay_model.csv` | 9 rows | Exact traced dynamic counts + 32-cycle `multu` sensitivity |
| `Source_Code/subjects/*.s` | deduplicated | Content-addressed MIPS32 assembly files (`<sha256>.s`) |
| `Source_Code/inputs/*.zip` | 4 archives | Immutable raw collection archives retaining original hashes |

## Distinctions Preserved
- **Assembly validity** ≠ **functional correctness** ≠ **numerical correctness** ≠ **ABI compliance** ≠ **simulator compatibility** ≠ **test detection effectiveness**.
- Never merge Chat and API denominators, and never treat `O3` agreement in QtSpim as full 267-case verification.
