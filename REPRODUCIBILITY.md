# Reproducibility Guide

**Corresponding Contact:** `b.mohamed2433@nu.edu.eg`  
**Repository:** https://github.com/Bahaa-E/mips32-llm-testing-research

## 1. Supported Environments & Dependencies

- **Operating Systems:** Windows 10/11, Linux, macOS (all offline verification scripts are cross-platform).
- **Python:** 3.10+ (core analysis scripts `build.py`, `analyze.py`, `evidence.py`, `robustness.py`, `taxonomy.py`, `qtcheck.py` use the Python standard library only).
- **Optional Third-Party Python Packages** (`requirements.txt`): `matplotlib`, `numpy`, `openpyxl`, `pillow`, `pypdf`, `python-pptx`, `reportlab`, `pypdfium2` (used for figure generation, workbook creation, slide building, and PDF verification).
- **External Simulators (for optional live replay only; binaries not redistributed here):**
  - **Java (JDK 17 or 21 for `replay.py`; JRE suffices for `independent.py`):** https://adoptium.net/temurin/releases/ (`replay.py` compiles `Replay.java` with `javac`)
  - **MARS 4.5 (`Mars4_5.jar`):** https://github.com/dpetersanderson/MARS/releases/tag/MARS%2Bv.4.5 (expected SHA-256: `ac340b676ba2b62246b9df77e62f81ad4447bcfd329ab539716bcd09950b7096`)
  - **QtSpim 9.1.24:** https://sourceforge.net/projects/spimsimulator/files/
- **LaTeX (for recompiling `Paper_Source/main.tex`):** TeX Live or MiKTeX (`pdflatex`, `IEEEtran` v1.8b bundled in `Paper_Source/`).

*Environment note:* Earlier internal packaging iterations referenced `@oai/artifact-tool` (not publicly installable); this repository's active pipeline does not require it.

## 2. Offline Verification (No Simulators or API Keys Needed)

```bash
python -m pip install -r requirements.txt
python -B verify.py
```

`verify.py` validates:
1. All SHA-256 checksums in `SHA256SUMS.txt`
2. Paper PDF (`MIPS_IEEE_Paper.pdf`, 5 pages) and all 7 vector PDF figures in `Paper_Source/`
3. All 10 PNG/SVG documentation figures in `docs/figures/`
4. `MIPS_Results.xlsx` (13 sheets, 394 live formulas, 0 error cells)
5. `MIPS_Presentation.pptx` (10 slides, 600s speaker notes)
6. All raw CSV, QtSpim, and 682-slot taxonomy invariants
7. Zero student IDs and zero unresolved template placeholders in tracked text sources

## 3. Rebuilding CSV Outputs, Figures, Workbook, and Paper

```bash
cd Source_Code
python -B build.py
python -B analyze.py
python -B evidence.py
python -B robustness.py
python -B taxonomy.py
python -B build_final_xlsx.py
python -B generate_docs_figures.py
cd ../Paper_Source
python generate_figures.py
pdflatex -interaction=nonstopmode -halt-on-error main.tex
pdflatex -interaction=nonstopmode -halt-on-error main.tex
```

## 4. Optional Live MARS Replay

```bash
cd Source_Code
python -B replay.py /path/to/Mars4_5.jar
python -B independent.py /path/to/Mars4_5.jar
```

*Security note:* Never execute untrusted LLM-generated assembly outside a simulator sandbox (MARS 4.5 or QtSpim 9.1.24). GitHub Actions runs **offline verification only** and never executes generated assembly.
