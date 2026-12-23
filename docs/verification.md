# Verification Checklist (`v1.0.3`)

Run the automated offline verifier at the repository root:
```powershell
python -B verify.py
```

`verify.py checks the archived package and structure; it does not re-run MARS or QtSpim.`

### What `verify.py` Enforces
1. **SHA-256 Integrity:** Every file listed in `SHA256SUMS.txt` matches its recorded digest (`SHA256SUMS.txt` excludes itself).
2. **Authoritative Paper & Source:** `paper/MIPS_IEEE_Balanced.pdf` (6 US Letter pages, 5 authors in order, 18 references), `paper/main.tex`, `paper/references.bib`, `paper/IEEEtran.cls`, `paper/generate_figures.py`, all 7 vector PDF figures, and all 8 `paper/data/*.csv` files exist.
3. **Workbook Audit:** `results/MIPS_Results.xlsx` contains all 18 expected worksheets, 8 charts, 0 external links, 0 Excel error cells, and 2,400 unique slots in `Slots_2400`.
4. **Presentation Audit:** `presentation/Can we trust AI-generated MIPS code_.pptx` is a valid ZIP with 10 slides and 10 speaker notes slides.
5. **Dataset & Benchmark Invariants:** 30 benchmark tasks (`prompts.json` and `*.s`), `2,400` planned slots, `2,398` received, `2,247` extracted, `2,140` assembled, `1,771` `O3`, `1,581` `O3+E8`, `1,565` full-267 (`900` chat + `665` API), `1,872` unique SHA-256 `Source_Code/subjects/*.s` files, `771` paired API, `95` vs. `85.59375`, and `682`-slot taxonomy.
6. **Extended QtSpim Audit:** All 11 hashes in `Extension/results/EXTENSION_SHA256SUMS.txt`, `204,128 / 205,920` completed positions, `814 = 734 + 74 + 6` disagreements, `781` `PROPOSED` and `33` `VERIFIED`.
7. **Privacy, Security & Link Check:** Zero student IDs, zero API keys/tokens, zero personal Windows paths, zero unresolved placeholders, and all relative Markdown links in `README.md`, `START_HERE.md`, and `REPRODUCIBILITY.md` resolve.
