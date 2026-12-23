# Start Here — MIPS32 LLM Testing Research (`v1.0.3`)

Welcome to **Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code** (Nile University · ECE342 Computer Organization · Project 5 · Fall 2026).

## Key Deliverables

| Artifact | Path | Description |
|---|---|---|
| Final IEEE Paper | [`paper/MIPS_IEEE_Balanced.pdf`](paper/MIPS_IEEE_Balanced.pdf) | Authoritative 6-page US Letter balanced PDF (18 refs, 5 authors) |
| Matching LaTeX Source | [`paper/main.tex`](paper/main.tex) | Exact source, `references.bib`, `IEEEtran.cls`, figures, and `data/` |
| Results Workbook | [`results/MIPS_Results.xlsx`](results/MIPS_Results.xlsx) | 18 worksheets, 8 charts, 2,400 planned slots (byte-for-byte original) |
| Final Presentation | [`presentation/Can we trust AI-generated MIPS code_.pptx`](<presentation/Can we trust AI-generated MIPS code_.pptx>) | 10-slide presentation + read-only exported PDF alongside it |
| Experiment Video | [MP4 (2:58, 156.93 MiB)](https://github.com/Bahaa-E/mips32-llm-testing-research/releases/download/v1.0.3/MIPS32_Experiment_Demonstration_v1.0.3.mp4) ([details](video/README.md)) | Final `v1.0.3` 1080p live experiment demonstration (release asset) |
| Extended QtSpim Data | [`Extension/results/`](Extension/results/) | 204,128 / 205,920 positions; 814 observed disagreements (781 proposed, 33 verified) |
| Benchmark & Raw Data | [`Source_Code/`](Source_Code/) | 30 reference `.s`, `prompts.json`, `task_cards.md`, 1,872 `subjects/`, `inputs/`, `results/` |
| Bug Taxonomy | [`Evidence/Bug_Taxonomy.csv`](Evidence/Bug_Taxonomy.csv) | All 682 failing/rejected API slots |
| Integrity Checksums | [`SHA256SUMS.txt`](SHA256SUMS.txt) | SHA-256 digests of every tracked file |

## Quick Verification (Windows PowerShell)

`verify.py checks the archived package and structure; it does not re-run MARS or QtSpim.`

```powershell
python -m pip install -r requirements.txt
python -B verify.py
```

## Four Distinct Levels of Reproducibility

1. **Archive Verification** (`python -B verify.py`) — Checks file presence, SHA-256 checksums, paper page/author/reference counts, workbook sheet/chart counts, `Extension/` invariants, and privacy/link hygiene. Runs offline in seconds without simulators.
2. **Offline Analysis Reproduction** (in a separate copy!) — Runs `build.py`, `analyze.py`, `qtcheck.py`, `evidence.py`, `robustness.py`, and `taxonomy.py` on archived raw inputs and simulator logs.
3. **Optional Simulator Reproduction** — Requires externally installed Java JDK, MARS 4.5 JAR, and (on Windows) QtSpim 9.1.24. See [`REPRODUCIBILITY.md`](REPRODUCIBILITY.md).
4. **AI Response Regeneration** — **Not performed** and not required; archived raw model responses live in `Source_Code/inputs/`.

## Publication Status & Version

- Project version: **`v1.0.3`**.
- Note: `paper/MIPS_IEEE_Balanced.pdf` and `paper/main.tex` retain their historical text *"The local v1.0.3 candidate is unpublished."* verbatim because protected research files are not edited during publication. The **v1.0.3** release is published here on GitHub.
- This is a university course research project — **not** peer-reviewed or IEEE-accepted.
- Private student IDs (`Team_Responsibilities.docx`) are excluded from this public repository and retained only in the university submission archive.
