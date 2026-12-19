# Adjustments Changelog (v3)

Everything from v2 **plus** every remaining offline checklist fix:

1. **Zero Unresolved Runtime Exceptions + Multi-Label Taxonomy (`Evidence/Bug_Taxonomy.csv`, `Source_Code/taxonomy.py`):**
   - Audited `Cohere_L3_R08` and `Q4096_L6_R07`: both execute pseudo-op `neg` (`sub $zero, rs`), trapping on `E7 = -2147483648` (`INT_MIN`). Unresolved runtime exceptions dropped from `2` to **`0`**.
   - Audited `Qoff_P2_R04`, `Qoff_P2_R06`, and `Qoff_P2_R10`: all three restore `$fp` before reading `$ra` from `4($fp)` and leave `$s` registers unsaved (`R06`/`R10` also omit `$sp+8`). Total `verified_source_audit` = **`29`**.
   - Added `secondary_bug_class` multi-label column (**`311`** slots carry co-occurring defects, e.g., `Qoff_A2_R07`: syntax `j $ra` + `$ra not saved`).
   - Added `dynamic_delay_model.csv` (exact traced counts from `A6.s`, `A1.s`, `L3.s`, `V1.s`, `P3.s` + 32-cycle `multu` sensitivity) and `literature_search_log.csv` (4 documented queries, Dec 19, 2026).

2. **Byte-Deterministic Rebuilds (`extra_plots.py`, `build_xlsx.py`):**
   - Added `invariant=1` to all ReportLab `Canvas(...)` calls and `--png` flag to keep `Source_Code/` clean.
   - Added fixed ZIP entry timestamps `(2026, 12, 19, 0, 0, 0)` in `build_xlsx.py`.
   - Re-running all 7 offline scripts (`build.py` → `build_xlsx.py`) preserves **100% SHA-256 determinism**!

3. **Excel Upgrade (`MIPS_Results.xlsx`):**
   - Expanded from 31 to **`33` worksheets**, **`294` live formulas**, **`4` native OOXML charts** (`chart2` updated to the 9 non-zero classes `A2:A10`). Added `Dynamic_Delay` and `Lit_Search_Log`.

4. **Strict OOXML PPTX (`MIPS_Presentation.pptx` & `MIPS_Talk.pdf`):**
   - Added `<a:xfrm>` inside `<p:grpSpPr>` on `slideMaster1.xml` & `slideLayout1.xml` and full `<p:txStyles>` inside `slideMaster1.xml` for strict ECMA-376 compliance. Updated Slides 5 & 10 to v3 metrics.

5. **Paper & BibTeX (`Paper_Source/main.tex`, `references.bib`, `MIPS_IEEE_Paper.pdf`):**
   - Tightened Table III (stacked blocks) and Table V widths to avoid `Overfull \hbox` in 2-column `IEEEtran`.
   - Added **FeedbackEval** (`arXiv:2504.06939`) and **InspectCoder** (`arXiv:2510.18327`) — now **`18` references (`16` papers + `1` website + `1` textbook)** plus `references.bib`.
   - Added Table VI (exact traced dynamic counts + 32-cyc `multu` sensitivity), Holm–Bonferroni sensitivity note, and `literature_search_log.csv` reference.

6. **Strict Harness v2, Legacy Cleanup, Demo HTML & Extensions Kit:**
   - Added `Source_Code/benchmark/harness_v2_strict.py` (helper-site 8-byte `$sp` alignment, exact helper argument checks, and `0xDEADBEEF` guard canaries).
   - Updated `harness.py` `refsource()` to fall back cleanly to bundled `A1.s`–`V6.s`.
   - Moved v1 scripts (`book.py`, `book.mjs`, `plots.py`, `rates.py`, `fonts.py`) to `Source_Code/legacy/`.
   - Updated `MIPS_Demo.html` title and added 3 real verified defect cards (`Qoff_V5_R04`, `Qoff_R2_R09`, `Cohere_A1_R01` / `L3_R08`).
   - Added unexecuted `Extensions_Kit/` (`prompts_plain_and_extended.json`, `run_feedback_loop.py`, `README.md`) — zero fabricated runs.

## External Items Still Requiring Your Action
- Replace `https://github.com/Bahaa-E/mips32-llm-testing-research` and `b.mohamed2433@nu.edu.eg` with your actual repository URL and team email.
- Compile `Paper_Source/main.tex` twice in Overleaf for camera-ready `IEEEtran` PDF and spot-check `MIPS_Results.xlsx` / `MIPS_Presentation.pptx` visually in Microsoft Office.
- If full Project 5 parity is required by the instructor, execute `Extensions_Kit/` with live API keys and `Mars4_5.jar` / `QtSpim 9.1.24`, plus manually audit the 67 static `add/sub/neg` candidates and 327 wrong-word errors.
