# Results Interpretation

1. **Ordinary tests significantly overstate correctness:** Under independent API evaluation, *pass@1* drops from **58.1%** (`O3`, 871/1,500) to **45.4%** (`O3+E8`, 681/1,500) and **44.3%** (All 267, 665/1,500). Nearly **22% (190/871)** of ordinary passers fail targeted boundary tests.
2. **Targeted vs. random detection is close at budget 8:** On 771 paired API procedures, `E8` flagged **95 (12.32%)** vs. **85.59 (11.10%)** random mean ($D = +1.22$ pp; 95% CI $[-0.59, +3.14]$ pp). Because the interval crosses zero (and 5 of 7 sensitivity checks cross zero), targeted testing is **not** claimed to be statistically superior overall. Both strategies catch bugs the other misses:
   - Arithmetic drove **60 / 95** targeted hits (`INT_MIN`, `0`, overflow edges).
   - Vectors slightly favored random (**20.09** vs. **18**), including `Q8192_R3_R08` (missed by all targeted tests, caught by all 32 random groups).
3. **Thinking budget matters for `Qwen4`:** At 8,192 max tokens, enabling thinking raised `O3+E8` *pass@1* from **24.3%** (73/300) to **60.7%** (182/300) despite fewer extracted files (270 vs. 293). At 4,096 tokens, 114 calls hit length stops (88 empty).
4. **Do not compare chat batches directly to fresh API calls:** `GPT-6.3` hit 900/900 (100%) in shared-context chat batches with 30.7% duplicate hashes and no snapshot ID, seed, temperature, or transcript logs.

![Targeted vs Random Detection by Condition and Family](figures/05_targeted_vs_random_detection.png)
![Cumulative Detection by Test Budget](figures/06_detection_by_budget.png)
