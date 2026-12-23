# Methodology

## 1. Benchmark Design (30 Task Contracts)

Thirty standalone MIPS32 procedure tasks (`probe`) span five content families of six (`Source_Code/benchmark/prompts.json`, `Source_Code/benchmark/task_cards.md`, and `Source_Code/benchmark/*.s`):
- **Arithmetic (`A1`–`A6`)**, **Loops (`L1`–`L6`)**, **Vectors (`V1`–`V6`)**, **Procedures (`P1`–`P6`)**, and **Remaining (`R1`–`R6`)**.
- Only `P3`, `P4`, and `P6` invoke an external helper (`P3`/`P4` save `$s0–$s2`; `P6` also saves `$s3`). No reference solution uses recursion, byte/halfword memory operations, or syscalls.

Each prompt specifies `$a0–$a2` inputs, `$v0` return word, explicit `nop` after control transfers, private `p_` labels, no I/O or syscalls, and preservation of `$s0–$s7`, `$fp`, `$gp`, `$ra`, and 8-byte-aligned `$sp`.

## 2. Eight Experimental Conditions Across Four Model Families (Kept Strictly Separate)

- **Shared-context chat batches (`GPT-6.3 Light/Medium/High`, 900 slots):** 10 batches per tier, all 30 tasks in one shared conversation context (Dec. 15–16, 2026). Lacks snapshot IDs, seeds, temperatures, token counts, finish reasons, and full transcripts; **704 distinct raw hashes** and **624 normalized sources**.
- **Independent hosted-API calls (1,500 slots):** 10 fresh calls/task (Dec. 17–18, 2026 UTC; `temp=0.2`, `top_p=0.95`, `stream=false`, `seed=null`; Cohere omitted `n=1` after HTTP 422). Covers `gemini-3.1-flash-lite` (4k), `command-a-03-2025` (4k), and three distinct `qwen/qwen4-35b-a3b` configurations (4k thinking enabled, 8k thinking enabled, 8k thinking disabled — **never merged**).
- An earlier **450-slot pilot** (512-token cap) is excluded in full.

## 3. Execution, 3-Bit Mask, and Statistical Estimator

- **MARS 4.5:** Pseudo-instructions ON, delayed branching OFF, 8,192-step limit.
- **Test bank (267 positions/task, 8,010 total across 30 references):** `O3` (3 ordinary) + `E8` (8 targeted boundary) + `R256` (32 groups of 8 random).
- **3-bit mask:** bit 1 = ABI post-return register/alignment check, bit 2 = read-only array preservation (`0..n-1`), bit 4 = helper call count.
- **Equal-budget gap (771 paired API procedures returning clean `P`/`W` words on all 264 extra cases):**
  `D = (100/n) * sum(E_i - (1/32)*sum(R_ig))` with 10,000 task-clustered bootstrap draws (`random.Random(342)` in `Source_Code/analyze.py`).
- **QtSpim 9.1.24:**
  - Ordinary (`O3`): 30 adapted controls, 1,347 API slots, 900 chat slots (`Source_Code/QtSpim_API_Check.zip`, `Source_Code/QtSpim_Results.zip`).
  - Extended (`E8+R256`): 30 reference controls (`7,920/7,920` matched) plus 780 selected unique API programs / 843 slots (`204,128 / 205,920` unique API positions executed; `Extension/results/`).
