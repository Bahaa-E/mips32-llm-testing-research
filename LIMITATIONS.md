# Limitations and Deviations from the Project Brief

## Key Limitations

1. **Statistical uncertainty:** On the 771 paired API procedures returning clean numerical words on all 264 extra cases, targeted testing flagged **95 (12.32%)** vs. **85.59 (11.10%)** random mean ($D = +1.22$ pp, 95% task-clustered bootstrap CI $[-0.59, +3.14]$ pp). Because the interval includes zero, superiority of targeted testing is **not** established.
2. **Selective extended QtSpim coverage:** Native QtSpim 9.1.24 verified **ordinary cases (`O3`)** for all 1,347 extractable API slots and 30 reference controls, and **extended `E8+R256`** for 30 reference controls (`7,920/7,920` matched) plus 780 selected unique API programs (`204,128 / 205,920` planned positions, **99.13%**). The **1,792** unrun positions do **not** count as agreements.
3. **Unverified causal explanations:** Among the **814 observed extended QtSpim disagreements** (`734` value differences + `74` QtSpim exception vs. MARS step-limit `L` + `6` other MARS `L` vs. QtSpim return values), **781 explanations are proposed** and only **33 are verified**. Within the **330** wrong-result API slots, **327** lack independent causal verification.
4. **Chat-UI provenance (`GPT-6.3`):** Batches ran 30 tasks per shared context without snapshot IDs, seeds, temperatures, token counts, finish reasons, or transcripts, yielding **704 distinct raw hashes** and **624 normalized sources** across **900** slots. Always analyze separately from independent API calls.
5. **Extraction sensitivity:** Strict unfenced `probe:` grading drops Cohere from **67** to **0** full-bank passes (all 300 Cohere outputs are Markdown-fenced) while Gemini retains **234**.
6. **Reasoning-budget truncation:** `MIPS_Router_900.zip` omits `reasoning_tokens` for `Q4096`; `Q8192` shows heavy reasoning usage, strongly indicating hidden reasoning exhausted `Q4096`'s 4,096-token budget (114 length stops, 88 empty).
7. **Incomplete literature search log:** `Source_Code/results/literature_search_log.csv` is incomplete and cannot establish priority.
8. **External simulator binaries not bundled:** `Mars4_5.jar` and QtSpim 9.1.24 are not redistributed in this repository; live re-execution requires installing them locally.
9. **Outstanding final video:** The final `v1.0.3` experiment recording was not attached (`video/README.md`).
10. **Publication status:** Course research project; **not** peer-reviewed or accepted by an IEEE conference.

## Deviations from the ECE342 Project 5 Course Brief

1. **Task structure:** 30 tasks in 5 content families (`A, L, V, P, R`) rather than 15 tasks across 3 pre-assigned difficulty levels. The structural levels (`16/11/3`) were assigned *post hoc* after observing results (see workbook sheet `Level_Mapping`).
2. **Prompt detail level:** One detailed specification prompt per task without a paired plain-English prompt arm.
3. **Recursion, byte/halfword, and syscall coverage:** None of the 30 reference solutions use recursion, byte/halfword memory operations, or syscall selection. Only `P3`, `P4`, and `P6` invoke an external helper using `$sp`.
4. **Selective extended QtSpim testing:** Extended `E8+R256` testing covered selected programs (`204,128 / 205,920` planned unique API positions) rather than all 2,400 slots.
5. **Feedback repair loop:** No feedback/repair rounds ran, so time-to-repair and post-feedback pass rates remain unknown.

Unexecuted templates for plain prompts, extra tasks, and a repair skeleton are archived in `Extensions_Kit/`, and the unexecuted strict harness template is in `Source_Code/benchmark/harness_v2_strict.py`.
