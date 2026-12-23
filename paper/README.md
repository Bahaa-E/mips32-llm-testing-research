# Paper Artifacts (`paper/`)

This directory contains the authoritative final **v1.0.3** balanced IEEE conference paper and its exact matching LaTeX source bundle.

## Authoritative PDF (Do Not Overwrite)

- **`MIPS_IEEE_Balanced.pdf`** (311,780 bytes, SHA-256 `8e3e070408e4ef3c244868347f9da8b65aec603807befae8fec03ebe586cc206`)
  - 6 pages, US Letter (`612 × 792 pt`), IEEEtran conference double-column layout, balanced final page
  - 5 authors in order: Bahaa Eldin Mohamed, Mazen Mohammed, Hazem Ayman, Ahmed Essam, Mohamed Tarek
  - 18 references (embedded `thebibliography`), existing Acknowledgment section, and methodological limitations preserved verbatim
  - Extracted byte-for-byte from `Can_we_Trust_AI_Updated.zip`. Do **not** overwrite this PDF with a freshly compiled copy (different LaTeX engines produce different PDF metadata/byte sizes).

> **Historical publication-status note:** The paper retains its original wording *"The local v1.0.3 candidate is unpublished."* to honor strict preservation rules. Version **v1.0.3** is published in this GitHub repository; see the root [`README.md`](../README.md) for current publication status.

## Matching LaTeX Source (`MIPS_IEEE_Balanced_Source.zip`)

| File | Description |
|---|---|
| `main.tex` | Authoritative LaTeX manuscript source (verbatim, embedded 18-entry `thebibliography`) |
| `references.bib` | Matching BibTeX bibliography file (18 entries) for reference managers |
| `IEEEtran.cls` | IEEEtran v1.8b conference class file (LPPL) |
| `generate_figures.py` | Regenerates all 7 vector PDF figures (and optional 300-DPI PNGs under `png/`) from `data/` |
| `rates.pdf`, `heatmap.pdf`, `difference.pdf`, `budget.pdf`, `taxonomy.pdf`, `path.pdf`, `delay.pdf` | Pre-generated vector PDF figures included by `main.tex` |
| `data/*.csv` | Exact plotting data CSVs (8 files matching `../Source_Code/results/*.csv` byte-for-byte) |

`main.pdf` from `MIPS_IEEE_Balanced_Source.zip` (263,307 bytes, Tectonic build with identical extracted text) is intentionally omitted here to avoid confusion with the authoritative `MIPS_IEEE_Balanced.pdf`.

## LaTeX Dependencies & Compilation

Install TeX Live or MiKTeX with the standard packages `graphicx`, `booktabs`, `amsmath`, `url`, and `fontenc` (`IEEEtran.cls` is bundled locally).

Always compile in a **temporary copy** so `MIPS_IEEE_Balanced.pdf` and the committed figures remain untouched:

```powershell
$tmp = Join-Path $env:TEMP "mips_paper_build"
Copy-Item -Recurse -Force paper $tmp
Set-Location $tmp
# Optional: regenerate figures from data/
python -B generate_figures.py
# Compile main.tex (two passes resolve cross-references; no bibtex run needed because references are embedded)
pdflatex -interaction=nonstopmode main.tex
pdflatex -interaction=nonstopmode main.tex
```

The resulting `main.pdf` should contain 6 US Letter pages with balanced final-page columns and all 18 references.
