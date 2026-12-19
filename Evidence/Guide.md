# Reading the evidence

Each row represents a scheduled response. Repeated source files can therefore contribute several rows. These five views overlap. Do not sum their row counts. The analysis uses existing observations throughout.

| File | Rows | Interpretation |
|---|---:|---|
| Ordinary_failures.csv | 476 | Extracted answers rejected by MARS or failing one of three initial tests |
| Additional_failures.csv | 190 | Initial API passes lost on eight targeted cases |
| Coverage.csv | 771 | Numerical comparison with complete outputs and clear masks on all cases |
| Shared_failures.csv | 294 | Identical failing words and masks in QtSpim and MARS across the three ordinary cases |
| Bug_Taxonomy.csv | 682 | Every failing/rejected API slot classified with explicit evidence basis |
| Chat_provenance.csv | 900 | Chat archive member, task, hashes and stored outcomes |

## Audit a response

Find the slot in Source_Code/results/slots.csv. The extracted text is Source_Code/subjects/HASH.s where HASH is code_sha256 (hash in Shared_failures). The 300 slots per setting come from 30 tasks and 10 repeats. Repeated hashes identify byte-identical extracted files. A different hash need not imply a different algorithm.

For API responses, search results/mars.tsv for TASK_HASH. The first three positions are ordinary, followed by eight targeted and 32 groups of eight random cases. Position numbers in the evidence start at one within each suite. Expected values and arguments come from benchmark/fixtures.json. Numeric outputs are word and mask. Mask bits 1, 2 and 4 mark saved state, array writes and helper count respectively. P means pass, W means wrong with clear mask, M indicates a nonzero mask, X an exception and L a step limit.

## Which explanations are supported?

The first MARS diagnostic assigns one category per rejected response. The full diagnostic remains available even when several errors occur. Of 369 assembled failures, four have specific source explanations recorded here. For 365 the outcome is known and the root cause is unresolved. A step limit does not prove an infinite loop. For overlapping ordinary outcomes, the priority is L, X, M, W. The example is the first position with that priority. Of 73 mask failures the selected masks were 1 for 39, 4 for 33 and 5 for one.

Among 190 lost passes, 96 showed only wrong words alongside possible passes. Of 76 with exceptions, 21 also had a wrong word. Of 18 reaching the step limit, two also had a wrong word. Only 95 of the 96 wrong-word-only targeted failures qualified for the paired comparison because one failed to complete the random bank.

Full coverage counts use unequal budgets. Both banks found 87, targeted alone found 8, random alone found 11 and neither found 665. For the equal-budget comparison divide the sum of random_groups_with_errors by 32. The result is 85.59375 versus 95 for eight targeted cases.

## Demonstration and provenance

Cohere_A2_R04 received 13 and 5. The code doubles their sum and shifts it back, producing 18 instead of 9. Look up file A2_d2c2ff94b077 in Source_Code/QtSpim_Results.zip for the console capture. In the same folder, QtSpim_API_Check.zip contains the wrapped program. The offline demo illustrates the first input and two Qwen counterexamples.

For chat, match source to an inner archive in inputs/GPT63_Light_Medium_High_All_30.zip and task to its assembly file. See gpt63_slot_level_900.csv and gpt63.csv.xz for archived checks. The 900 files have 624 distinct extracted hashes. Hashes establish file identity. They cannot establish independent generation, unseen tests or an immutable service revision.

Rebuild these CSV files by running python -B evidence.py in Source_Code after the main analysis. No hosted model calls or additional simulator runs are needed.


## Bug Taxonomy Ledger (Added)

`Bug_Taxonomy.csv` (682 rows) covers **every** failing or rejected API slot (`1,500 - 153 non-extracted - 665 full pass = 682`). Each row records `bug_class`, `sub_detail`, `classification_basis` (`mars_diagnostic`, `verified_source_audit`, `runtime_mask_and_static`, `structural_static`, or `runtime_event_unresolved`), and `evidence_note`.

Rebuild with `python -B taxonomy.py` inside `Source_Code/`. Note that `Wrong syscall` (0; forbidden by prompt) and `Wrong load/store width` (0; word-only tasks, though `Gemini_L2_R04` uses `lb` on an uninitialized stack byte) are N/A under the task contract. v3 update: **0 unresolved runtime exceptions** (both `Cohere_L3_R08` and `Q4096_L6_R07` verified as `neg` / `sub $zero, rs` traps on `INT_MIN`). The 70 trapping-arithmetic entries include 3 verified audits + 67 static `add/addi/sub/neg` candidates. `Qoff_P2_R04/R06/R10` are also line-by-line audited (29 verified audits total). A `secondary_bug_class` column records co-occurring defects on 311 slots without double-counting.
