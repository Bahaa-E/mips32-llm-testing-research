![Animated MIPS32 single-cycle processor datapath hero banner for Beyond Basic Testing](docs/assets/hero-banner.svg)

# Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code

[![Verify Research Repository](https://github.com/Bahaa-E/mips32-llm-testing-research/actions/workflows/verify.yml/badge.svg)](https://github.com/Bahaa-E/mips32-llm-testing-research/actions/workflows/verify.yml)
[![Release](https://img.shields.io/github/v/release/Bahaa-E/mips32-llm-testing-research)](https://github.com/Bahaa-E/mips32-llm-testing-research/releases)
[![Python 3.10+](https://img.shields.io/badge/Python-3.10%2B-3776AB)](https://www.python.org/)

**Course:** ECE342 Computer Organization · **Department:** Computer Engineering · **Semester:** Fall 2026  
**Authors:** Bahaa Eldin Mohamed · Mazen Mohammed · Hazem Ayman · Ahmed Essam · Mohamed Tarek  
**Contact:** `b.mohamed2433@nu.edu.eg` · **Repository:** https://github.com/Bahaa-E/mips32-llm-testing-research

[Interactive Website](https://bahaa-e.github.io/mips32-llm-testing-research/) · [Paper (PDF)](MIPS_IEEE_Paper.pdf) · [Video Walkthrough (MP4)](docs/video/MIPS_Experiment_Walkthrough.mp4) · [Captions (SRT)](docs/video/captions.srt) · [Results Workbook](MIPS_Results.xlsx) · [Presentation (PPTX)](MIPS_Presentation.pptx) · [Presentation (PDF)](MIPS_Presentation.pdf) · [Offline Demo](MIPS_Demo.html) · [Source Code](Source_Code/) · [Benchmark](benchmark/) · [QtSpim Verification](docs/simulator-validation.md) · [Verification Guide](docs/verification.md) · [Release v1.0.1](https://github.com/Bahaa-E/mips32-llm-testing-research/releases/tag/v1.0.1)

---

## Abstract

A MIPS32 procedure can return the expected word while corrupting a saved register or crashing on a boundary input. We evaluate first attempts across **30 MIPS32 tasks**, **four model families** (two commercial, two open-weight), and **2,400 planned slots** (**900** shared-context chat batches; **1,500** independent API calls). Under independent API evaluation in MARS 4.5, **871 of 1,500** calls passed three ordinary examples (`O3`; *pass@1* = **58.1%**), **681** passed eight targeted boundary tests (`O3+E8`; **45.4%**), and **665** passed all 267 cases (**44.3%**). We classify all **682** failing or rejected API slots (29 manually audited; 0 unresolved runtime exceptions; 311 secondary multi-label tags). Among **771** paired API procedures returning clean numerical words on all 264 extra cases, targeted tests flagged **95 (12.32%)** versus **85.59 (11.10%)** on average for eight random tests ($D = +1.22$ pp; 95% task-clustered bootstrap CI: $[-0.59, +3.14]$ pp). In QtSpim 9.1.24 ordinary checks, **1,137 of 1,144** comparable triples matched MARS (**99.39%**), while **46** slots showed parse asymmetry and **7** diverged in output value. All **900** shared-context chat files passed the full bank.

> **Important methodological distinction:** Shared-context chat batches (`GPT-6.3`, 900 slots; 30.7% duplicate hashes; no snapshot IDs/seeds/temperatures/transcripts) and independent API calls (1,500 slots) are **always reported separately**. Because the 95% bootstrap CI crosses zero, targeted testing is **not** claimed to be statistically superior to random testing overall.

---

## Research Pipeline

![Animated evaluation pipeline showing real attrition from 30 tasks and 2,400 planned slots to 682-slot taxonomy and QtSpim cross-verification](docs/assets/workflow-animated.svg)

```mermaid
flowchart LR
    A["30 MIPS32 Tasks<br/>(A, L, V, P, R)"] --> B["8 Conditions<br/>(2,400 planned slots)"]
    B --> C["Chat Batches<br/>(GPT-6.3: 900)"]
    B --> D["Independent API<br/>(4 configs + Cohere: 1,500)"]
    C --> E["Extraction<br/>(2,247 total)"]
    D --> E
    E --> F["MARS 4.5 Assembly<br/>(2,140 assembled)"]
    F --> G["O3 / E8 / R256<br/>(267 cases/task)"]
    E --> H["QtSpim 9.1.24<br/>(O3 only: 1,347 API)"]
    G --> I["682-Slot Taxonomy<br/>+ Eq.-Budget Stats"]
    H --> I
```

![Collection and Evaluation Attrition Funnel](docs/figures/01_collection_funnel.png)

## Real Recorded Failure Spotlight (`Q8192_L3_R01`)

![Animated recorded failure trace for Q8192_L3_R01 showing O3 passing, R256 missing x=0, and E8 catching the bug](docs/assets/l3-failure-demo.svg)

*Even when comments state the right specification ("m == 0 -> exactly one digit"), `Q8192_L3_R01` leaves `$t1 = 0` and jumps straight to `p_done`—passing all 3 ordinary inputs and all 32 random groups, yet returning `0` instead of `1` on targeted input `x = 0`.*

---

## Research Questions

1. **RQ1 (*pass@1*):** What is first-attempt *pass@1* across models, configurations, task families, and post-hoc derived difficulty tiers?
2. **RQ2 (Defects & Simulators):** Which defect classes account for all **682** failing or rejected API responses, and where do MARS 4.5 and QtSpim 9.1.24 disagree?
3. **RQ3 (Targeted vs. Random):** Given an equal budget of eight additional inputs beyond `O3`, how often do targeted (`E8`) and random (`R256` = 32×8) tests expose wrong words in the same procedure?

---

## Models and Experimental Configurations (300 Planned Slots Each)

An earlier 450-slot pilot (512-token cap) is **excluded in full** from all primary results.

| Condition | Model ID | Track / Weights | License | Token Cap | Planned | Extracted | Assembled | O3 Pass | O3+E8 Pass | Paired | All 267 |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| GPT-6.3 Light | GPT-6.3 (chat UI) | Commercial (closed) | Proprietary | UI | 300 | 300 | 300 | 300 | 300 | 300 | 300 |
| GPT-6.3 Medium | GPT-6.3 (chat UI) | Commercial (closed) | Proprietary | UI | 300 | 300 | 300 | 300 | 300 | 300 | 300 |
| GPT-6.3 High | GPT-6.3 (chat UI) | Commercial (closed) | Proprietary | UI | 300 | 300 | 300 | 300 | 300 | 300 | 300 |
| Gemini | `gemini-3.1-flash-lite` | Commercial (closed) | Proprietary | 4,096 | 300 | 300 | 296 | 258 | 234 | 248 | 234 |
| Cohere | `command-a-03-2025` | Open-weight (API) | CC-BY-NC 4.0 | 4,096 | 300 | 300 | 265 | 124 | 67 | 90 | 67 |
| Qwen4 4096 on | `qwen/qwen4-35b-a3b` | Open-weight (API) | Apache 2.0 | 4,096 | 300 | 184 | 176 | 139 | 125 | 130 | 120 |
| Qwen4 8192 on | `qwen/qwen4-35b-a3b` | Open-weight (API) | Apache 2.0 | 8,192 | 300 | 270 | 250 | 208 | 182 | 194 | 174 |
| Qwen4 8192 off | `qwen/qwen4-35b-a3b` | Open-weight (API) | Apache 2.0 | 8,192 | 300 | 293 | 253 | 142 | 73 | 109 | 70 |
| **API Subtotal** | — | — | — | — | **1,500** | **1,347** | **1,240** | **871** | **681** | **771** | **665** |
| **All Slots** | — | — | — | — | **2,400** | **2,247** | **2,140** | **1,771** | **1,581** | **1,671** | **1,565** |

Collection exclusions (non-overlapping stage exits except empty responses): **2** uncertain timeouts (`Q4096_A1_R04`, `Q4096_P6_R05`), **141** token-limit terminations (including **110** empty responses — do not double-count), **6** ambiguous fences, **4** invalid fences, and **107** MARS assembly rejections.

![First-Attempt pass@1 by Condition](docs/figures/03_ordinary_vs_targeted_pass1.png)

---

## Key Quantitative Findings

### 1. Targeted vs. Random Testing at Equal Budget (771 Paired API Responses)

Among the **771** API ordinary passers returning clean numerical words on all 264 extra positions:

$$D = \frac{100}{n}\sum_{i=1}^{n}\left(E_i - \frac{1}{32}\sum_{g=1}^{32} R_{ig}\right)$$

| Metric | Value |
|---|---:|
| Targeted (`E8`) wrong-word detections | **95** (12.32%) |
| Random mean (`R256` = 32 groups of 8) | **85.59375** (11.10%) |
| Detection gap $D$ | **+1.22 percentage points** |
| 95% task-clustered bootstrap CI (10,000 draws, seed 342) | **$[-0.59, +3.14]$ pp** *(crosses zero)* |
| Practical grading impact (`O3` → `E8` losses) | **190 / 871 (21.81%)** — 96 wrong words, 76 exceptions, 18 step limits |
| Random-only failures (`E8` pass, `R256` fail) | **16** |

![Bootstrap CI and Exploratory Sensitivity Checks](docs/figures/07_bootstrap_ci_sensitivity.png)

### 2. Bug Taxonomy Across All 682 Failing/Rejected API Slots

Total = `1,347` extractable API slots − `665` full-bank passers = **682** (**29** manually audited line-by-line; **0** unresolved runtime exceptions; **311** secondary multi-label tags):

| Bug Class (Primary) | Slots | % of 682 | Real Verified Example |
|---|---:|---:|---|
| Semantic / logic (wrong word) | 330 | 48.4% | `Cohere_A2_R04`, `Q8192_L3_R01`, `Q8192_R3_R08` |
| Syntax / assembler error | 107 | 15.7% | `Cohere_A1_R05`, `Q4096_L1_R06` (RISC-V `srli`) |
| Trapping `add/sub/neg` candidates* | 70 | 10.3% | `Cohere_A1_R01`, `Cohere_L3_R08` (`neg INT_MIN`), `Q4096_L6_R07` |
| Infinite loop / step limit | 63 | 9.2% | `Cohere_L3_R10` (missing `mflo`) |
| Calling-convention / helper clobber | 61 | 8.9% | `Cohere_P4_R02`, `Cohere_P6_R01`, `Q8192_P3_R01` |
| `$s` register not saved | 37 | 5.4% | `Cohere_P4_R01`, `Qoff_L3_R04` |
| Stack misuse | 7 | 1.0% | `Qoff_V5_R04` (frame self-overwrite), `Qoff_P2_R04/R06/R10` |
| Off-by-one loop | 6 | 0.9% | `Cohere_V6_R03/R04/R09`, `Q4096_P6_R09`, `Q4096_R6_R09` |
| `$ra` not saved | 1 | 0.1% | `Qoff_R2_R09` (secondary: `Qoff_A2_R07` `j $ra`) |
| Unresolved runtime exceptions | 0 | 0.0% | Audited to 0 (2 `INT_MIN` `neg` traps resolved from v2) |

*\*Cross-check against `MIPS_Root_Cause_Audit.zip` resolves those 70 trapping slots into **57** arithmetic overflows, **6** runtime misaligned word accesses (`Cohere_V1_R06`, `Qoff_A6_R07/R10`, `Qoff_R3_R01`, `Qoff_V3_R05/R07`), **3** other invalid pointers (`Qoff_V2_R01/R09`, `Q8192_R3_R06`), and **4** stack traps (`Cohere_V6_R08`, `Qoff_P5_R02/R03/R10`). Scanning all 1,347 extracted API files confirms **0** `syscall` instructions and **1** byte load (`lb` in `Gemini_L2_R04`).*

![Error Category Distribution](docs/figures/09_error_category_distribution.png)

### 3. QtSpim 9.1.24 vs. MARS 4.5 Cross-Simulator Verification (O3 Only)

> **Scope note:** QtSpim verification for API responses covers the **3 ordinary cases (`O3`) only** (the 30 reference controls passed `O3+E8` = 330 positions). The remaining **264 / 267 (98.9%)** API test positions ran in **MARS 4.5 only**.

- Reference controls: **30 / 30** passed (adapted wrapper syntax)
- API slots evaluated: **1,347** (**1,248** unique programs; **0** pending)
- QtSpim statuses: **851** `pass`, **307** `failed_test`, **117** `parse_error`, **49** `runtime_error`, **23** `timed_out`
- Direct comparison: **1,144** comparable triples → **1,137 exact matches (99.39%)** (**843** shared passes + **294** shared failures), **7 value differences** (6 unique programs — all undefined OOB or uninitialized reads), **203 uncompared** (incl. **46 parse asymmetries**: 28 MARS-only, 18 QtSpim-only).

![QtSpim vs MARS Cross-Verification](docs/figures/08_mars_vs_qtspim.png)

---

## Walkthrough Video

- **Video (MP4, 4:32, 1080p, 14.58 MB):** [docs/video/MIPS_Experiment_Walkthrough.mp4](docs/video/MIPS_Experiment_Walkthrough.mp4) (also attached to [Release v1.0.1](https://github.com/Bahaa-E/mips32-llm-testing-research/releases/tag/v1.0.1))
- **Captions (SRT, 49 cues):** [docs/video/captions.srt](docs/video/captions.srt)
- **Errata:** In Scene 9, the recorded narration and captions state `2,103` SHA-256 hashes (reflecting commit `a887e9a` when the video was recorded). The current `main` branch lists `2,105` SHA-256 hashes because later files (including the video assets) were added. The video was not re-recorded.

---

## Reproducibility & Verification

```bash
python -m pip install -r requirements.txt
python -B verify.py
```

Expected output confirms checksums, raw CSV invariants, the 5-page paper PDF, 7 paper vector PDFs, 10 documentation figures, 13-sheet `MIPS_Results.xlsx` (394 live formulas, 0 errors), and 10-slide presentation. See [REPRODUCIBILITY.md](REPRODUCIBILITY.md) and [docs/verification.md](docs/verification.md) for full reproduction steps (including external MARS 4.5 / QtSpim 9.1.24 downloads — binaries are not redistributed here).

---

## Repository Structure

| Path | Description |
|---|---|
| `MIPS_IEEE_Paper.pdf` / `Paper_Source/` | Final 5-page IEEE paper, LaTeX source, 18 verified refs (`references.bib`), `IEEEtran.cls`, 7 vector PDF figures |
| `MIPS_Results.xlsx` | Single formula-driven workbook (13 sheets, 394 live formulas, 0 errors) |
| `MIPS_Presentation.pptx` / `MIPS_Presentation.pdf` | 10-slide presentation deck with 600s timed speaker notes |
| `MIPS_Demo.html` | Offline interactive defect viewer |
| `Source_Code/` | Deterministic analysis scripts, raw input archives (`inputs/`), deduplicated `.s` programs (`subjects/`), `results/*.csv`, `QtSpim_*.zip` |
| `benchmark/` | 30 reference `.s` solutions, `prompts.json`, `fixtures.json`, harness scripts |
| `Evidence/` | Response-level CSV ledgers incl. `Bug_Taxonomy.csv` (682 rows) |
| `Extensions_Kit/` | Unexecuted templates (plain prompts, `REC1–3`/`MEM1–2`/`SYS1–2`, 3-round repair skeleton) |
| `docs/` | Extended research documentation & 10 PNG+SVG figures (`docs/figures/`) |
| `CITATION.cff` / `CONTRIBUTORS.md` / `LICENSE_NOTES.md` | Machine-readable citation, exact team roles, and license separation |

---

## Citation

Use GitHub's **"Cite this repository"** button or cite via [CITATION.cff](CITATION.cff). See [LIMITATIONS.md](LIMITATIONS.md) for full scope limits and deviations from the ECE342 Project 5 course brief.

**Acknowledgements:** Completed for ECE342 Computer Organization (Computer Engineering, Fall 2026). External simulators referenced: MARS 4.5 (Vollmar & Sanderson, 2006) and QtSpim / SPIM (Larus).
