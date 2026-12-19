# Changelog

## v1.0.0 — 2026-12-19 (Verified Public-Ready Research Release)
- Scrubbed all student IDs from paper (`main.tex`, `main.pdf`, `main_plain.txt`), presentation (`build_presentation.py`, `MIPS_Presentation.pptx`, `MIPS_Presentation.pdf`), `README.md`, and Office/PDF metadata; removed `Team_Responsibilities.docx`.
- Filled real repository URL (`https://github.com/Bahaa-E/mips32-llm-testing-research`) and corresponding contact (`b.mohamed2433@nu.edu.eg`).
- Verified all 18 references: fixed `[8]` authors to **Leung, Gordon, Kazakou, Rajasekhar** (removed unverified DOI handle) and expanded `[13]` initials to full names.
- Cross-checked all 70 `v3` trapping `add/sub/neg` slots against `MIPS_Root_Cause_Audit.zip` (`57` overflow, `6` runtime misaligned accesses, `3` invalid pointers, `4` stack traps) and confirmed `0` syscalls + `1` `lb` (`Gemini_L2_R04`).
- Consolidated Excel workbook `MIPS_Results.xlsx` to 13 cleanly named sheets (394 live formulas, recalculated with 0 errors, local `absPath` metadata scrubbed).
- Added 10 PNG+SVG figures in `docs/figures/`, `CITATION.cff`, `CONTRIBUTORS.md`, `METHODOLOGY.md`, `DATASET.md`, `LIMITATIONS.md`, `REPRODUCIBILITY.md`, `docs/*.md`, `.gitattributes`, `.gitignore`, and `.github/workflows/verify.yml`.
- Updated paper abstract to 197 words (5 balanced IEEE double-column pages, 0 `Overfull \hbox`).
