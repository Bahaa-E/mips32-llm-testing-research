# Changelog

## v1.0.1 — 2026-12-19 (Audit-Polished Research Release)
- **Presentation (`MIPS_Presentation.pptx` / `.pdf`):** Expanded speaker notes to ~1,500 spoken words (10:00 total timing across 10 slides) and raised all body/table text to >= 18 pt and chart labels to >= 14 pt.
- **Paper (`MIPS_IEEE_Paper.pdf` / `Paper_Source/`):** Added `hyperref` (40 clickable links, `/Title` & `/Author` metadata with no local paths/usernames), resolved the `OT1/ptm/m/scit` font warning (0 font warnings), reduced `Underfull \hbox` warnings (0 at badness 10000), moved `TABLE II` after its first text reference, enlarged `Fig. 5` footnote & padded `Fig. 7` labels, cleaned prose/abbreviations/comments, and added `[Accessed: Dec. 19, 2026].` to `[17]`. Maintained 5 pages, 0 `Overfull \hbox`, and 0 changed numerical findings.
- **Docs & Website:** Clarified JDK requirement for `replay.py` in `REPRODUCIBILITY.md`, fixed stale path in `LICENSE_NOTES.md`, clarified `O3`-only API QtSpim scope (vs. 30 reference controls at `O3+E8 = 330` positions) in `README.md`, added video errata note (`2,103` recorded vs. `2,105` current `main` hashes), added walkthrough video & captions cards and `focus-visible` outlines to the website, and updated release links to `v1.0.1`.
- **Release Assets:** Created `v1.0.1` (leaving `v1.0.0` untouched) with complete `RELEASE_SHA256SUMS.txt` covering all 8 payload assets including the MP4 walkthrough video and SRT captions.

## v1.0.0 — 2026-12-19 (Verified Public-Ready Research Release)
- Scrubbed all student IDs from paper (`main.tex`, `main.pdf`, `main_plain.txt`), presentation (`build_presentation.py`, `MIPS_Presentation.pptx`, `MIPS_Presentation.pdf`), `README.md`, and Office/PDF metadata; removed `Team_Responsibilities.docx`.
- Filled real repository URL (`https://github.com/Bahaa-E/mips32-llm-testing-research`) and corresponding contact (`b.mohamed2433@nu.edu.eg`).
- Verified all 18 references: fixed `[8]` authors to **Leung, Gordon, Kazakou, Rajasekhar** (removed unverified DOI handle) and expanded `[13]` initials to full names.
- Cross-checked all 70 `v3` trapping `add/sub/neg` slots against `MIPS_Root_Cause_Audit.zip` (`57` overflow, `6` runtime misaligned accesses, `3` invalid pointers, `4` stack traps) and confirmed `0` syscalls + `1` `lb` (`Gemini_L2_R04`).
- Consolidated Excel workbook `MIPS_Results.xlsx` to 13 cleanly named sheets (394 live formulas, recalculated with 0 errors, local `absPath` metadata scrubbed).
- Added 10 PNG+SVG figures in `docs/figures/`, `CITATION.cff`, `CONTRIBUTORS.md`, `METHODOLOGY.md`, `DATASET.md`, `LIMITATIONS.md`, `REPRODUCIBILITY.md`, `docs/*.md`, `.gitattributes`, `.gitignore`, and `.github/workflows/verify.yml`.
- Updated paper abstract to 197 words (5 balanced IEEE double-column pages, 0 `Overfull \hbox`).
