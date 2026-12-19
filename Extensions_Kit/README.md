# Extensions Kit (Unexecuted Templates)

This directory contains **unexecuted** ready-to-run templates for completing the remaining Project 5 experimental axes that require live LLM API calls or local MARS/QtSpim binaries. **No fabricated outputs or scores are included.**

- `prompts_plain_and_extended.json`:
  - Plain-English prompt variants for all 30 existing benchmark tasks (`plain_variants_30`).
  - 7 new extension task cards covering **recursion** (`REC1`–`REC3`), **byte/halfword memory** (`MEM1`–`MEM2`), and **syscalls/I/O** (`SYS1`–`SYS2`), complete with plain prompts, detailed prompts, and test cases.
- `run_feedback_loop.py`: Skeleton 3-round feedback/repair loop to collect assembler errors / exceptions / wrong outputs and compute `pass@1` (`round 0`) vs. `pass-after-feedback` (`rounds 1–3`).
- Use `Source_Code/benchmark/harness_v2_strict.py` for any new runs to enforce helper-site 8-byte `$sp` alignment, helper argument values, and `0xDEADBEEF` guard canaries.
