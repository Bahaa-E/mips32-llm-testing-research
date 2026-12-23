# Research Overview (`v1.0.3`)

This ECE342 Computer Organization course research project investigates a practical grading question: **when an LLM writes MIPS32 assembly that passes basic classroom examples, how often does it actually work across boundary inputs, ABI checks, random inputs, and a second simulator?**

## Study Scope
- **30 MIPS32 task contracts** in 5 content families (`A` Arithmetic, `L` Loops, `V` Vectors, `P` Procedures, `R` Remaining)
- **8 experimental conditions** across **4 model families** (2 commercial closed-weight, 2 open-weight via hosted APIs; 3 distinct Qwen configurations never merged)
- **2,400 planned response slots** (`900` shared-context GPT-6.3 chat batches + `1,500` independent API calls; `2,398` received)
- **267 test positions per task** (`O3` ordinary + `E8` targeted + `R256` random; 8,010 reference positions total)
- **Dual-simulator check:** MARS 4.5 (all 267 positions) + QtSpim 9.1.24 (`O3` on 1,347 API slots & 30 controls; extended `E8+R256` on 30 controls & 780 selected unique API programs = `204,128 / 205,920` positions)
- **Exhaustive 682-slot bug taxonomy** + single-cycle 800 ps delay model (static & traced dynamic)

See [`../README.md`](../README.md) for summary tables and [`../paper/MIPS_IEEE_Balanced.pdf`](../paper/MIPS_IEEE_Balanced.pdf) for the authoritative 6-page balanced IEEE paper.
