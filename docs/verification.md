# Verification Checklist

Run the automated verifier at the repository root:
```bash
python -B verify.py
```

### What `verify.py` Enforces
1. **SHA-256 Integrity:** Every file listed in `SHA256SUMS.txt` matches its exact recorded digest (`SHA256SUMS.txt` does not hash itself).
2. **Paper & Figures:** `MIPS_IEEE_Paper.pdf` and `Paper_Source/main.pdf` exist (5 pages), all 7 vector PDF figures exist in `Paper_Source/`, and all 10 PNG+SVG figures exist in `docs/figures/`.
3. **Workbook Audit:** `MIPS_Results.xlsx` contains all 13 sheets (9 primary + 4 raw audit tabs), ≥ 350 live formulas, and **0** Excel error cells.
4. **Presentation Audit:** `MIPS_Presentation.pptx` has 10 slides with speaker notes preserved.
5. **Dataset Invariants:** `2,400` slots, `2,247` extracted, `2,140` assembled, `1,771` O3, `1,581` O3+E8, `1,565` full-267, `771` paired API, `95` vs `85.59375`, `1,347` QtSpim API (`1,137` match, `7` diff, `203` uncompared), `682`-slot taxonomy (`29` audited, `0` unresolved, `311` secondary tags).
6. **Privacy Check:** Zero student IDs and zero unresolved template placeholders across tracked text sources.
