# Limitations and Deviations from the Project Brief

## Key Limitations

1. **Statistical uncertainty:** On the 771 paired API procedures, targeted testing flagged **95 (12.32%)** vs. **85.59 (11.10%)** random mean ($D = +1.22$ pp, 95% CI $[-0.59, +3.14]$ pp). Five of seven exploratory sensitivity intervals cross zero (no Holm–Bonferroni multiplicity adjustment). Superiority of targeted testing is **not** established.
2. **QtSpim coverage scope:** Native Linux QtSpim 9.1.24 verified the **3 ordinary cases (`O3`) only**. The remaining **264 / 267 (98.9%)** test positions ran in **MARS 4.5 only**.
3. **Chat-UI provenance (`GPT-6.3`):** Batches ran 30 tasks per shared context without snapshot IDs, seeds, temperatures, token counts, finish reasons, or transcripts, yielding **276 / 900 (30.7%)** duplicate hashes. Always analyze separately from independent API calls.
4. **Extraction sensitivity:** Strict unfenced `probe:` grading drops Cohere from **67** to **0** full-bank passes (all 300 Cohere outputs are Markdown-fenced) while Gemini retains **234**.
5. **Reasoning-budget truncation:** `MIPS_Router_900.zip` omits `reasoning_tokens` for `Q4096`; `Q8192` averaged 3,402.3 / 3,898.5 completion tokens, strongly indicating hidden reasoning exhausted `Q4096`'s 4,096-token budget (114 length stops, 88 empty).
6. **Formal verification scope:** Within the 330 semantic/logic slots, 327 rely on runtime outcome flags pending full per-line formal proof.
7. **Unverified external simulator binaries locally:** `Mars4_5.jar` and QtSpim 9.1.24 are not redistributed in this repository; live re-execution requires installing Java + `Mars4_5.jar` + QtSpim locally.

## Deviations from the ECE342 Project 5 Course Brief

1. **Task structure:** 30 tasks in 5 content families (`A, L, V, P, R`) rather than 15 tasks across 3 pre-assigned difficulty levels. Table III in the paper provides a *post-hoc* derived 3-tier difficulty split based on empirical API full-bank *pass@1* tertiles (not pre-registered).
2. **Prompt detail level:** One detailed specification prompt per task without a paired plain-English prompt arm.
3. **Recursion, byte/halfword, and syscall coverage:** None of the 30 reference solutions use recursion, byte/halfword memory operations, or syscalls (syscalls were forbidden by the prompt contract, yielding 0 wrong-syscall errors). Only `P3`, `P4`, and `P6` invoke an external helper using `$sp`.
4. **QtSpim full-suite coverage:** `O3` only (`264 / 267 = 98.9%` MARS-only).
5. **Feedback repair loop:** Up to 3 rounds of feedback (*pass-after-feedback*) were not executed because no API keys were allocated for iterative reruns.

Unexecuted ready-to-run templates for plain prompts, `REC1–3`, `MEM1–2`, `SYS1–2`, and a 3-round repair skeleton are archived in `Extensions_Kit/`.
