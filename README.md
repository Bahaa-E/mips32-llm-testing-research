![Animated MIPS32 single-cycle processor datapath hero banner for Beyond Basic Testing](docs/assets/hero-banner.svg)

# Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code

[![Verify Research Repository](https://github.com/Bahaa-E/mips32-llm-testing-research/actions/workflows/verify.yml/badge.svg)](https://github.com/Bahaa-E/mips32-llm-testing-research/actions/workflows/verify.yml)
[![Release v1.0.3](https://img.shields.io/badge/version-v1.0.3-blue)](https://github.com/Bahaa-E/mips32-llm-testing-research/releases/tag/v1.0.3)
[![Python 3.10+](https://img.shields.io/badge/Python-3.10%2B-3776AB)](https://www.python.org/)

**Quick Links:** [Start Here](START_HERE.md) · [Final IEEE Paper (PDF)](paper/MIPS_IEEE_Balanced.pdf) · [LaTeX Source](paper/main.tex) · [Results Workbook (XLSX)](results/MIPS_Results.xlsx) · [Presentation (PPTX)](<presentation/Can we trust AI-generated MIPS code_.pptx>) · [Presentation (PDF)](<presentation/Can we trust AI-generated MIPS code_.pdf>) · [Experiment Video (MP4, 2:58)](https://github.com/Bahaa-E/mips32-llm-testing-research/releases/download/v1.0.3/MIPS32_Experiment_Demonstration_v1.0.3.mp4) · [Reproducibility Guide](REPRODUCIBILITY.md) · [Citation](CITATION.cff) · [License Notes](LICENSE_NOTES.md)

> **Publication status note (v1.0.3):** The authoritative paper [`paper/MIPS_IEEE_Balanced.pdf`](paper/MIPS_IEEE_Balanced.pdf) and its matching source [`paper/main.tex`](paper/main.tex) retain their historical wording *"The local v1.0.3 candidate is unpublished."* unchanged under strict artifact preservation rules. Version **v1.0.3** is now published in this repository. This is a university course research project — it is **not** peer-reviewed and has **not** been accepted by an IEEE conference.

---

## 1. Research Overview

A generated MIPS32 procedure can pass three ordinary classroom examples while corrupting callee-saved registers, crashing on a boundary input, or returning wrong values on unseen inputs. This study evaluates first-attempt correctness across **30 standalone MIPS32 procedure tasks**, **8 experimental conditions across 4 model families**, and **2,400 planned response slots** (`900` shared-context chat batches + `1,500` independent hosted-API calls), evaluated in **MARS 4.5** and cross-checked in **QtSpim 9.1.24**.

Of **871** API programs that passed the three ordinary tests (`O3`), **206 (23.65%)** failed the additional tests (`E8` targeted boundary or `R256` random tests). Extended QtSpim testing covered **204,128 of 205,920** planned unique API test positions (**99.13%**) and recorded **814 observed disagreements** (`781` explanations proposed, `33` verified).

## 2. Research Questions

1. **RQ1:** What is first-attempt *pass@1* across models, configurations, and task families?
2. **RQ2:** Which defect classes account for all 682 failing or rejected API responses, and where do MARS 4.5 and QtSpim 9.1.24 disagree?
3. **RQ3:** Given an equal budget of eight additional inputs, how often do targeted and random tests expose wrong results in the same procedure?

## 3. Team and University

**Nile University** · Computer Engineering · **ECE342 Computer Organization — Project 5** · Fall 2026  
El Sheikh Zayed, Giza, Egypt · Repository: https://github.com/Bahaa-E/mips32-llm-testing-research

| Order | Author | Email | Primary Contribution |
|---:|---|---|---|
| 1 | Bahaa Eldin Mohamed | `b.mohamed2433@nu.edu.eg` | Project coordination and IEEE paper |
| 2 | Mazen Mohammed | `m.mohammed2467@nu.edu.eg` | MIPS32 tasks and test inputs |
| 3 | Hazem Ayman | `H.Ayman2487@nu.edu.eg` | AI generation and Python automation |
| 4 | Ahmed Essam | `a.essam2467@nu.edu.eg` | MARS and QtSpim testing |
| 5 | Mohamed Tarek | `m.tarek2472@nu.edu.eg` | Results analysis and figures |

*Note: Private student IDs in the internal course `Team_Responsibilities.docx` are excluded from the public repository and preserved only in the private university submission archive.*

## 4. Benchmark Design

- **30 task contracts** (`Source_Code/benchmark/prompts.json`, `Source_Code/benchmark/task_cards.md`, and 30 reference solutions `Source_Code/benchmark/*.s`), evenly split across five content families:
  - **Arithmetic (`A1`–`A6`)**, **Loops (`L1`–`L6`)**, **Vectors (`V1`–`V6`)**, **Procedures (`P1`–`P6`)**, and **Remaining (`R1`–`R6`)**.
  - Only `P3`, `P4`, and `P6` call external helpers (`P3`/`P4` save `$s0–$s2`; `P6` also saves `$s3`). No reference solution uses recursion, byte/halfword memory instructions, or syscalls.
- **267 test positions per task** (**8,010** total reference positions in `Source_Code/benchmark/fixtures.json`):
  - **`O3`**: 3 ordinary classroom examples
  - **`E8`**: 8 targeted boundary/edge-case tests
  - **`R256`**: 256 random tests arranged as **32 groups of 8**
- **3-bit harness mask** alongside the modulo-$2^{32}$ return word: bit 1 = ABI post-return register/alignment check, bit 2 = read-only array preservation (`0..n-1`), bit 4 = helper call count. An unexecuted upgraded harness template (`Source_Code/benchmark/harness_v2_strict.py`) adds guard canaries and helper-argument checks for future work.

## 5. Experimental Conditions

The study evaluates **8 experimental conditions across 4 model families** — **not** 8 independent model families. The shared-context chat UI track (`900` slots) and hosted-API track (`1,500` slots) are strictly separated in reporting, and the three Qwen configurations are never merged. An earlier 450-slot pilot (512-token cap) is excluded in full.

| # | Condition | Model Identifier (from manifest) | Track / Access | Max Tokens | Thinking Mode | Planned Slots |
|---:|---|---|---|---:|---|---:|
| 1 | `GPT_Light` | GPT-6.3 Light (chat UI) | Shared chat UI | — | UI default | 300 |
| 2 | `GPT_Medium` | GPT-6.3 Medium (chat UI) | Shared chat UI | — | UI default | 300 |
| 3 | `GPT_High` | GPT-6.3 High (chat UI) | Shared chat UI | — | UI default | 300 |
| 4 | `Gemini` | `gemini-3.1-flash-lite` | Hosted API (Google) | 4,096 | Default | 300 |
| 5 | `Cohere` | `command-a-03-2025` | Hosted API (Cohere) | 4,096 | Default | 300 |
| 6 | `Q4096` | `qwen/qwen4-35b-a3b` | Hosted API (NVIDIA) | 4,096 | Enabled (default) | 300 |
| 7 | `Q8192` | `qwen/qwen4-35b-a3b` | Hosted API (NVIDIA) | 8,192 | Enabled (default) | 300 |
| 8 | `Qoff` | `qwen/qwen4-35b-a3b` | Hosted API (NVIDIA) | 8,192 | Disabled (`enable_thinking=false`) | 300 |

API generation parameters recorded in `Source_Code/inputs/*/plan.json` (Dec. 17–18, 2026 UTC): `temperature=0.2`, `top_p=0.95`, `stream=false`, `seed=null` (Cohere omitted `n=1` after HTTP 422). Chat batches ran Dec. 15–16, 2026 with 30 tasks per shared conversation context (no snapshot IDs, seeds, temperatures, or token counts recorded).

## 6. Testing Methodology

1. **Extraction (`Source_Code/build.py`, `Source_Code/benchmark/extract.py`):** Extracts standalone `probe` procedures from raw responses archived in `Source_Code/inputs/`, deduplicating by SHA-256 into `Source_Code/subjects/<sha256>.s`.
2. **Primary execution (MARS 4.5):** Pseudo-instructions enabled, delayed branching disabled, 8,192-step limit, 267 tests per task (`Source_Code/Replay.java`, `Source_Code/replay.py`, `Source_Code/independent.py`).
3. **Ordinary QtSpim check (`O3`):** All 30 adapted reference controls plus 1,347 extractable API slots and 900 chat slots (`Source_Code/QtSpim_API_Check.zip`, `Source_Code/QtSpim_Results.zip`, `Source_Code/qtcheck.py`).
4. **Extended QtSpim check (`E8 + R256`):** Selected **780 unique API programs (843 API slots)** that passed `O3` in both simulators plus all 30 reference controls (`Extension/`). Unrun cases do **not** count as agreements.

## 7. Main Results

### Headline Pipeline Counts (All 2,400 Planned Attempts)

| Measurement | Count | Notes |
|---|---:|---|
| Planned attempts | 2,400 | 30 tasks × 10 repeats × 8 conditions |
| Received responses | 2,398 | 2 uncertain API timeouts (`Q4096_A1_R04`, `Q4096_P6_R05`) |
| Non-empty responses | 2,288 | 110 empty responses (`88` Q4096, `22` Q8192) |
| Extracted programs | 2,247 | 900 chat + 1,347 API |
| Unique archived assembly files | 1,872 | SHA-256 content-addressed in `Source_Code/subjects/` |
| Assembled programs (MARS 4.5) | 2,140 | 900 chat + 1,240 API (`107` assembly rejections) |
| Ordinary-test passes (`O3`) | 1,771 | 900 chat + 871 API |
| Ordinary + targeted passes (`O3+E8`) | 1,581 | 900 chat + 681 API |
| Full 267-case-bank passes (`O3+E8+R256`) | 1,565 | 900 chat + 665 API (`206/871 = 23.65%` API ordinary passers failed later) |

### Per-Condition Summary (`Source_Code/results/summary.csv`)

| Condition | Planned | Available | Extracted | Assembled | `O3` Pass | `O3+E8` Pass | Full 267 Pass | Paired | Targeted `W` | Random Mean `W` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `GPT_Light` | 300 | 300 | 300 | 300 | 300 | 300 | 300 | 300 | 0 | 0.00 |
| `GPT_Medium` | 300 | 300 | 300 | 300 | 300 | 300 | 300 | 300 | 0 | 0.00 |
| `GPT_High` | 300 | 300 | 300 | 300 | 300 | 300 | 300 | 300 | 0 | 0.00 |
| `Gemini` | 300 | 300 | 300 | 296 | 258 | 234 | 234 | 248 | 14 | 11.03 |
| `Cohere` | 300 | 300 | 300 | 265 | 124 | 67 | 67 | 90 | 23 | 15.75 |
| `Q4096` | 300 | 298 | 184 | 176 | 139 | 125 | 121 | 130 | 5 | 9.38 |
| `Q8192` | 300 | 300 | 270 | 250 | 208 | 182 | 174 | 194 | 14 | 16.56 |
| `Qoff` | 300 | 300 | 293 | 253 | 142 | 73 | 69 | 109 | 39 | 32.88 |
| **All** | **2,400** | **2,398** | **2,247** | **2,140** | **1,771** | **1,581** | **1,565** | **1,671** | **95** | **85.59** |

*Warning:* The 900 GPT-6.3 chat-UI outputs (704 distinct raw hashes, 624 normalized sources) come from shared 30-task conversations and must **not** be directly compared against the 1,500 independent API calls.

## 8. Cross-Simulator Verification (MARS 4.5 vs. QtSpim 9.1.24)

- **Ordinary (`O3`) check (`Source_Code/results/qt_api.csv`):** Among **1,144** comparable triples, **1,137 matched MARS (99.39%)** — comprising **843** shared passes and **294** shared failures (agreement alone does not establish correctness). **46** slots showed parse asymmetry and **7** diverged in value.
- **Extended (`E8 + R256`) check (`Extension/results/qtspim_e8_r256_summary.csv`):**
  - Reference controls: **30/30** tasks matched across **7,920/7,920** positions (264 per task, 0 disagreements).
  - Unique API programs (`780` programs): **204,128 / 205,920** planned positions executed (**99.13%**; 1,792 not run and excluded from agreement denominators):
    - `197,784` exact matches (`198,518` comparable-word denominator → **99.6303%** word agreement)
    - `5,518` both exception (`X`)
    - `12` both step-limit/timeout (`L`)
    - **`814` observed disagreements = `734` + `74` + `6`:**
      - `734` value differences (`value_difference`)
      - `74` QtSpim exception vs. MARS step-limit `L` (`qtspim_exception_vs_mars_L`)
      - `6` other MARS `L` vs. QtSpim return values (`5` returning `0 0`, `1` returning `1 0`)
  - **Evidence status:** *"814 observed disagreements; 781 explanations proposed, 33 verified."* Proposed explanations in `Extension/results/qtspim_e8_r256_disagreements.csv` are **not** presented as experimentally confirmed root causes.

## 9. Bug Taxonomy

All **682** failing or rejected API slots are classified in `Evidence/Bug_Taxonomy.csv` and `Source_Code/results/bug_taxonomy_slots.csv` (and workbook sheet `Bug_Ledger_682`):

- Largest primary failure group: **wrong results (`330 / 682`)**
- Co-occurring defects: **311** programs carry **323** secondary multi-label tags
- Manual source audits: **29** verified slots; **0** unresolved runtime exceptions
- Exact root cause remains unverified independently for **327 of 330** wrong-result slots.

## 10. Statistical Analysis

- **Equal-budget paired API comparison (`Source_Code/results/comparison.csv`):** Among **771** paired API attempts returning clean numerical words on all 264 extra cases:
  - 8 targeted boundary inputs (`E8`): **95 / 771 (12.32%)** detected wrong results
  - 8 random inputs (mean over 32 groups): **85.59 / 771 (11.10%)**
  - Difference: $D = +1.22$ pp (95% task-clustered bootstrap CI: $[-0.59, +3.14]$ pp, 10,000 draws; **includes zero**). Superiority of targeted testing is **not** established.
- **Delay model (`Source_Code/results/delay_model.csv`, `dynamic_delay_model.csv`):** Single-cycle 800 ps/instruction body latency across all 30 reference solutions plus traced dynamic counts.

## 11. Research Limitations & Deviations

- **No plain-prompt comparison arm:** Every task used one detailed specification prompt.
- **No feedback/repair experiments:** Zero feedback rounds ran; time-to-repair and post-feedback pass rates remain unknown.
- **No claim of full implementation-guide compliance:** Structural levels (`16/11/3`) were assigned *post hoc* after observing results. No reference task tests recursion, syscall selection, or byte/halfword loads/stores.
- **Selective extended QtSpim testing:** 1,792 of 205,920 planned unique API positions did not run; unrun cases never count as agreements.
- **Shared chat context & duplication:** All 900 GPT-6.3 outputs came from 30 shared chats (704 distinct raw hashes, 624 normalized sources), without snapshot IDs, seeds, or token counts.
- **Limited root-cause verification:** 327 of 330 wrong-result slots and 781 of 814 extended QtSpim disagreements lack independent causal verification.
- **Incomplete literature log:** `Source_Code/results/literature_search_log.csv` is incomplete and cannot establish priority.
- **Unexecuted extension templates:** Templates in `Extensions_Kit/` and `harness_v2_strict.py` were not executed.
- **Academic status:** Course research project; **not** peer-reviewed or IEEE-accepted.

See [`LIMITATIONS.md`](LIMITATIONS.md) for the complete list.

## 12. Repository Structure

```text
mips32-llm-testing-research/
├── README.md                  # This overview (v1.0.3)
├── START_HERE.md              # Quick-start guide for readers and reviewers
├── REPRODUCIBILITY.md         # Offline verification, analysis, and simulator replay guide
├── CITATION.cff               # Citation metadata (v1.0.3)
├── CHANGELOG.md               # Version history (v1.0.0, v1.0.1, v1.0.3)
├── LICENSE_NOTES.md           # Third-party notices and unresolved licensing status
├── requirements.txt           # Python dependencies
├── verify.py                  # Offline archive/structure/hash verifier (no simulators)
├── SHA256SUMS.txt             # SHA-256 checksums for all tracked repository files
├── paper/                     # Final balanced IEEE paper PDF, LaTeX source, figures, data
│   ├── MIPS_IEEE_Balanced.pdf # Authoritative 6-page IEEE PDF (byte-for-byte preserved)
│   ├── main.tex               # Matching LaTeX source (embedded 18-entry bibliography)
│   ├── references.bib         # BibTeX bibliography (18 entries)
│   ├── IEEEtran.cls           # IEEEtran v1.8b class
│   ├── generate_figures.py    # Figure-generation script
│   ├── *.pdf                  # 7 vector PDF figures
│   └── data/                  # 8 plotting CSVs
├── presentation/              # Authoritative final 10-slide presentation (.pptx + read-only .pdf)
├── results/
│   └── MIPS_Results.xlsx      # Authoritative 18-sheet Excel workbook (8 charts)
├── Source_Code/               # Original scripts, benchmark, raw archives, subjects, results
│   ├── benchmark/             # 30 reference .s files, prompts.json, task_cards.md, fixtures, harnesses
│   ├── inputs/                # Immutable raw AI response archives and generation manifests
│   ├── subjects/              # 1,872 unique SHA-256-indexed MIPS32 assembly files
│   ├── results/               # mars.tsv, primary.csv, qt_api.csv, slots.csv, summary.csv, etc.
│   ├── legacy/                # Archived v1.0.0/v1.0.1 scripts (reference only)
│   └── *.py, Replay.java, *.zip, gpt63.csv.xz, gpt63_slot_level_900.csv
├── Extension/                 # Extended QtSpim 9.1.24 E8+R256 verification scripts & results
│   └── results/               # 11 hashed evidence files + EXTENSION_SHA256SUMS.txt
├── Evidence/                  # Exhaustive 682-slot taxonomy and audit CSV tables
├── Extensions_Kit/            # Unexecuted future-work prompt/repair templates
├── video/                     # Published v1.0.3 experiment video link, metadata & SHA-256 (release asset)
├── docs/                      # Supporting guides, SVG assets, and PNG/SVG summary figures
├── website/                   # Optional React research website (contains v1.0.1-era UI copy)
└── MIPS_Demo.html             # Offline interactive bug-taxonomy failure viewer
```

*Note:* Raw response archives are retained at `Source_Code/inputs/` (rather than moved to a new top-level `raw_responses/` directory) so that `Source_Code/build.py` and existing relative paths work unchanged.

### Experiment Video (`v1.0.3` Release Asset)

- **Watch / Download:** [MIPS32_Experiment_Demonstration_v1.0.3.mp4](https://github.com/Bahaa-E/mips32-llm-testing-research/releases/download/v1.0.3/MIPS32_Experiment_Demonstration_v1.0.3.mp4) — **`2:58`** (`178.667 s`), **`156.93 MiB`** (`164,553,027` bytes), `1920×1080` `30 fps` H.264 / 48 kHz stereo AAC (details & SHA-256 in [`video/README.md`](video/README.md)).

## 13. Installation

- **Python 3.10+** (core analysis scripts `build.py`, `analyze.py`, `qtcheck.py`, `evidence.py`, `robustness.py`, `taxonomy.py` use the Python standard library only):
  ```powershell
  python -m pip install -r requirements.txt
  ```
- **Java JDK 17 or 21** (optional live MARS replay only): https://adoptium.net/temurin/releases/
- **MARS 4.5** (not bundled): https://github.com/dpetersanderson/MARS/releases/tag/MARS%2Bv.4.5
- **QtSpim 9.1.24** (not bundled; Windows required for `Extension/` UIA worker): https://sourceforge.net/projects/spimsimulator/files/
- **LaTeX** (optional paper recompilation): MiKTeX or TeX Live (`IEEEtran.cls` is bundled in `paper/`).

## 14. Reproducibility Quick Start

`verify.py checks the archived package and structure; it does not re-run MARS or QtSpim.`

```powershell
# 1. Verify archive integrity, SHA-256 checksums, paper, workbook, Extension data, and privacy
python -B verify.py

# 2. Reproduce CSV summaries offline in a separate copy (never overwrite archived files)
$tmp = Join-Path $env:TEMP "mips_repro"
Copy-Item -Recurse -Force Source_Code "$tmp\Source_Code"
Copy-Item -Recurse -Force Evidence "$tmp\Evidence"
Set-Location "$tmp\Source_Code"
python -B analyze.py
python -B qtcheck.py
```

See [`REPRODUCIBILITY.md`](REPRODUCIBILITY.md) for full details separating archive verification, offline analysis reproduction, paper compilation, optional simulator replay, and (unperformed) AI response regeneration.

## 15. Citation & Version

- **Version:** `v1.0.3` (see [`CHANGELOG.md`](CHANGELOG.md) and [`CITATION.cff`](CITATION.cff)).
- No DOI has been assigned. Cite the repository URL and authors in order: Bahaa Eldin Mohamed, Mazen Mohammed, Hazem Ayman, Ahmed Essam, and Mohamed Tarek.

## 16. AI Assistance Disclosure

> AI tools assisted with code, analysis, drafting and revision. ChatGPT was also used to organize project files, assist with some literature searching and apply formatting edits. Claude was used to help understand some concepts, review the paper and suggest formatting changes. Generated programs under evaluation are archived separately from these materials.

This disclosure mirrors the Acknowledgment section in [`paper/MIPS_IEEE_Balanced.pdf`](paper/MIPS_IEEE_Balanced.pdf) verbatim. No new model calls or simulator experiments were run for the v1.0.3 repository publication update.

## 17. Dependencies and Licensing

- Python dependencies are listed in [`requirements.txt`](requirements.txt) and verified against script imports.
- **No blanket open-source license** has been applied to the entire repository because formal team-wide licensing approval has not been recorded. Third-party model, simulator, and LaTeX class notices (including Cohere `CC-BY-NC 4.0`, Qwen `Apache 2.0`, MARS academic license, QtSpim BSD, and IEEEtran LPPL) are preserved in [`LICENSE_NOTES.md`](LICENSE_NOTES.md).
