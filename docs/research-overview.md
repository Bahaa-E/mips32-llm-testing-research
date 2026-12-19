# Research Overview

This ECE342 Computer Organization course research project investigates a practical grading question: **when an LLM writes MIPS32 assembly that passes basic classroom examples, how often does it actually work across boundary inputs, ABI checks, random inputs, and a second simulator?**

## Study Scope
- **30 MIPS32 task contracts** in 5 content families (`A` Arithmetic, `L` Loops, `V` Vectors, `P` Procedures, `R` Remaining)
- **8 model configurations** across 4 model families (2 commercial closed-weight, 2 open-weight via hosted APIs)
- **2,400 planned response slots** (`900` shared-context GPT-6.3 chat batches + `1,500` independent API calls)
- **267 test positions per task** (`O3` ordinary + `E8` targeted + `R256` random; 8,010 reference positions total)
- **Dual-simulator check:** MARS 4.5 (all 267 positions) + QtSpim 9.1.24 (`O3` ordinary cases only)
- **Exhaustive 682-slot bug taxonomy** + single-cycle 800 ps delay model (static & traced dynamic)

See [../README.md](../README.md) for summary tables and [../MIPS_IEEE_Paper.pdf](../MIPS_IEEE_Paper.pdf) for the complete 5-page IEEE paper.
