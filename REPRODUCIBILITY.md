# Reproducibility Guide (`v1.0.3`)

This guide separates **archive verification**, **offline analysis reproduction**, **paper compilation**, **optional simulator reproduction**, and **AI response regeneration**.

> **Important:** `verify.py checks the archived package and structure; it does not re-run MARS or QtSpim.`

---

## 1. Software Requirements & Supported Operating Systems

- **Operating Systems:** Windows 10/11 (recommended for full parity; required for `Extension/` QtSpim UIA scripts), Linux, or macOS (all offline Python scripts and MARS replay are cross-platform).
- **Python:** 3.10 or later.
  - Core scripts (`build.py`, `analyze.py`, `qtcheck.py`, `evidence.py`, `robustness.py`, `taxonomy.py`) use the **Python standard library only**.
  - Optional packages for verification, workbook inspection, plotting, and PDF checks:
    ```powershell
    python -m pip install -r requirements.txt
    ```
- **Java (optional live MARS replay only):** JDK 17 or 21 (`javac` + `java` on `PATH` for `replay.py`, which compiles `Replay.java`): https://adoptium.net/temurin/releases/
- **MARS 4.5 (`Mars4_5.jar`, NOT bundled):** https://github.com/dpetersanderson/MARS/releases/tag/MARS%2Bv.4.5  
  Verify SHA-256: `ac340b676ba2b62246b9df77e62f81ad4447bcfd329ab539716bcd09950b7096`
- **QtSpim 9.1.24 (NOT bundled):** https://sourceforge.net/projects/spimsimulator/files/
- **LaTeX (optional paper recompilation):** MiKTeX or TeX Live (`pdflatex` with `graphicx`, `booktabs`, `amsmath`, `url`, `fontenc`). `IEEEtran.cls` is bundled in `paper/`.

## 2. Expected Directory Structure

```text
mips32-llm-testing-research/
├── verify.py / SHA256SUMS.txt / requirements.txt
├── paper/          # MIPS_IEEE_Balanced.pdf, main.tex, references.bib, IEEEtran.cls, *.pdf, data/
├── presentation/   # Can we trust AI-generated MIPS code_.pptx (+ read-only .pdf)
├── results/        # MIPS_Results.xlsx (18 sheets, 8 charts)
├── Source_Code/    # benchmark/, inputs/, subjects/ (1,872 .s), results/, scripts, QtSpim_*.zip
├── Extension/      # Extended QtSpim 9.1.24 scripts & results/ (EXTENSION_SHA256SUMS.txt)
├── Evidence/       # 682-slot taxonomy and audit CSVs
├── Extensions_Kit/ # Unexecuted templates (not run)
└── video/          # Published v1.0.3 experiment video link, metadata & SHA-256 (release asset)
```

## 3. Level 1 — Archive Integrity Verification (Offline, Safe)

Run from the repository root (does **not** modify files, does **not** run MARS or QtSpim):

```powershell
python -B verify.py
```

This checks:
- Every file digest in `SHA256SUMS.txt`
- `paper/MIPS_IEEE_Balanced.pdf` (6 US Letter pages, 5 authors in order, 18 references) and matching source/figure/data files
- `results/MIPS_Results.xlsx` (18 exact worksheets, 8 charts, 0 external links, 0 error cells, 2,400 unique slots)
- `presentation/Can we trust AI-generated MIPS code_.pptx` (10 slides, 10 notes slides)
- Core CSV and `Source_Code/subjects/*.s` invariants (2,400 planned, 2,398 received, 2,247 extracted, 2,140 assembled, 1,771 `O3`, 1,581 `O3+E8`, 1,565 full-267, 1,872 unique `.s` files, 30 benchmark tasks)
- `Extension/results/` checksums (11 files) and extended QtSpim totals (`204,128 / 205,920`, `814 = 734 + 74 + 6`, `781` proposed / `33` verified)
- Privacy, secret, and relative Markdown link checks

## 4. Level 2 — Offline Analysis Reproduction (Use a Separate Copy)

Always run reproduction scripts inside a **temporary copy** because they overwrite derived files under `Source_Code/results/` and `Source_Code/subjects/`:

```powershell
$tmp = Join-Path $env:TEMP "mips32_repro_check"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
New-Item -ItemType Directory -Path $tmp | Out-Null
Copy-Item -Recurse "Source_Code" "$tmp\Source_Code"
Copy-Item -Recurse "Evidence" "$tmp\Evidence"

Set-Location "$tmp\Source_Code"
python -B build.py
python -B analyze.py
python -B qtcheck.py
python -B evidence.py
python -B robustness.py
python -B taxonomy.py
```

Expected headline checks in `Source_Code/results/summary.csv`:
- `All`: `2400` planned, `2398` available, `2247` extracted, `2140` assembled, `1771` ordinary passes, `1581` `O3+E8` passes, `1671` paired (`900` chat + `771` API), `95` targeted `W` vs `85.59375` random mean `W`.
- Full 267-case passes in `slots.csv` (`ordinary=='PPP'`, `targeted=='PPPPPPPP'`, `random=='P'*256`): `900` chat + `665` API = **`1,565`**.

## 5. Regenerating Paper Figures and Compiling the IEEE PDF

Work in a temporary copy so the authoritative `paper/MIPS_IEEE_Balanced.pdf` is never overwritten:

```powershell
$tmp = Join-Path $env:TEMP "mips32_paper_check"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
Copy-Item -Recurse "paper" $tmp

Set-Location $tmp
python -B generate_figures.py
pdflatex -interaction=nonstopmode main.tex
pdflatex -interaction=nonstopmode main.tex
```

*Note:* `main.tex` embeds `\begin{thebibliography}{18}` directly, so `bibtex` is not required to compile (`references.bib` is provided for bibliography managers).

## 6. Level 3 — Optional Live Simulator Reproduction (Separate, Slow)

> **Security warning:** Never execute untrusted LLM-generated assembly outside a simulator sandbox (MARS 4.5 or QtSpim 9.1.24).

### MARS 4.5 Replay (in an isolated copy)

```powershell
Set-Location "$tmp\Source_Code"
python -B replay.py "C:\path\to\Mars4_5.jar"
python -B independent.py "C:\path\to\Mars4_5.jar"
```

### Extended QtSpim 9.1.24 Runner (Windows + interactive desktop + PowerShell)

Inspect options without executing simulator runs:

```powershell
python -B Extension/run_qtspim_overnight.py --help
python -B Extension/run_qtspim_e8_r256.py --help
```

The archived extended run (`Extension/results/`) evaluated selected programs only (780 unique API programs / 843 slots + 30 reference controls). Unrun cases do **not** count as agreements.

## 7. Level 4 — AI Response Regeneration (Not Performed)

No live API calls or chat-UI regenerations are performed or required. All original raw responses and manifests remain archived untouched under `Source_Code/inputs/`.
