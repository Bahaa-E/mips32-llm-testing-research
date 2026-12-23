# Dataset Documentation (`v1.0.3`)

## Primary Dataset Summary (2,400 Planned Slots)

| Subset | Planned | Received | Non-Empty | Extracted | Assembled | `O3` Pass | `O3+E8` Pass | Paired | All 267 |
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

| File | Description |
|---|---|
| `results/MIPS_Results.xlsx` | Authoritative 18-sheet Excel workbook (8 charts, 2,400 unique slots) |
| `Source_Code/results/slots.csv` | Complete 2,400-row per-slot outcome matrix (`O3`, `E8`, `R256` strings, hashes, status) |
| `Source_Code/results/primary.csv` | Raw extraction & manifest metadata for all 2,400 slots |
| `Source_Code/results/summary.csv` | Per-condition and aggregate summary counts |
| `Source_Code/results/mars.tsv` | Per-subject MARS 4.5 outputs across 267 positions |
| `Source_Code/results/qt_api.csv` | QtSpim 9.1.24 ordinary-case (`O3`) results (1,347 API slots) |
| `Source_Code/results/literature_search_log.csv` | Recorded literature search log (incomplete; dates preserved verbatim) |
| `Source_Code/gpt63.csv.xz` / `gpt63_slot_level_900.csv` | Archived GPT-6.3 chat-track execution data |
| `Source_Code/subjects/*.s` | **1,872** unique SHA-256 content-addressed MIPS32 assembly files |
| `Source_Code/inputs/` | 4 raw response ZIP archives + `MIPS_Chat_30_Tasks.txt` (all `raw_sha256` verified) |
| `Source_Code/QtSpim_API_Check.zip` & `QtSpim_Results.zip` | Archived QtSpim `O3` check and result bundles |
| `Extension/results/` | 11 hashed extended QtSpim (`E8+R256`) evidence files + `EXTENSION_SHA256SUMS.txt` |
| `Evidence/Bug_Taxonomy.csv` | Exhaustive 682-slot defect taxonomy (29 audited, 0 unresolved, 311 secondary tags) |

## Distinctions Preserved
- **Planned attempts** ≠ **received responses** ≠ **extracted programs** ≠ **unique programs** ≠ **successful programs**.
- **Observed disagreements (814)** ≠ **proposed explanations (781)** ≠ **verified explanations (33)**.
- Never merge Chat and API denominators, and never merge the three Qwen configurations.
