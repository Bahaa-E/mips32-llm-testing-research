# Methodology

## 1. Benchmark Design (30 Task Contracts)

Thirty standalone MIPS32 procedure tasks (`probe`) span five content families of six:
- **Arithmetic (`A1`–`A6`):** saturating signed add, floor average, unsigned compare, unsigned abs diff, rotate left, sign-extend 12-bit.
- **Loops (`L1`–`L6`):** popcount, trailing zeros, decimal digit count, integer square root, collinearity/GCD-style loops, multi-step arithmetic loops.
- **Vectors (`V1`–`V6`):** array reductions, scans, comparisons, and in-place/read-only word operations.
- **Procedures (`P1`–`P6`):** multi-call / helper-interacting procedures (`P3`, `P4`, `P6` invoke an external helper using `$sp`).
- **Remaining (`R1`–`R6`):** bit-reversal, carry/helper, increasing-run, and mixed logic tasks.

Each prompt specifies `$a0–$a2` inputs, `$v0` return word, explicit `nop` after control transfers, private `p_` labels, no I/O or syscalls, and preservation of `$s0–$s7`, `$fp`, `$gp`, `$ra`, and 8-byte-aligned `$sp`.

## 2. Collection Tracks (Kept Strictly Separate)

- **Shared-context chat batches (`GPT-6.3 Light/Medium/High`, 900 slots):** 10 batches per tier, all 30 tasks in one shared conversation context (Dec 15–16, 2026). Lacks snapshot IDs, seeds, temperatures, token counts, finish reasons, and full transcripts; **276/900 (30.7%)** duplicate hashes.
- **Independent API calls (1,500 slots):** 10 fresh calls/task (Dec 17–18, 2026 UTC; `temp=0.2`, `top_p=0.95`, no seed; Cohere omitted `n=1` after HTTP 422). Covers `gemini-3.1-flash-lite` (4k), `command-a-03-2025` (4k), and `qwen/qwen4-35b-a3b` (4k thinking on, 8k thinking on, 8k thinking off).
- An earlier **450-slot pilot** (512-token cap) is excluded in full from all primary results.

## 3. Execution, 3-Bit Mask, and Statistical Estimator

- **MARS 4.5:** Pseudo-instructions ON, delayed branching OFF, 8,192-step limit.
- **Test bank (267 positions/task, 8,010 total across 30 references):** `O3` (3 ordinary) + `E8` (8 targeted boundary) + `R256` (32 groups of 8 random).
- **3-bit mask:** bit 1 = ABI post-return register/alignment check, bit 2 = read-only array preservation, bit 4 = helper call count.
- **Equal-budget gap (771 paired API procedures returning clean `P`/`W` words on all 264 extra cases):**
  `D = (100/n) * sum(E_i - (1/32)*sum(R_ig))` with 10,000 task-clustered bootstrap draws (`random.Random(342)` consumed sequentially across Chat then API in `Source_Code/analyze.py`).
- **QtSpim 9.1.24:** Replayed `O3` only (30 adapted controls, 1,347 API slots, 900 chat slots).
