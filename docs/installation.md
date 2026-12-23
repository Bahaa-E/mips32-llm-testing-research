# Installation Guide

## Core Offline Verification (Minimal Setup)
Requires **Python 3.10+** only (no Java, QtSpim, or API keys needed):
```powershell
git clone https://github.com/Bahaa-E/mips32-llm-testing-research.git
cd mips32-llm-testing-research
python -m pip install -r requirements.txt
python -B verify.py
```

`verify.py checks the archived package and structure; it does not re-run MARS or QtSpim.`

## Optional External Simulators (Live Replay Only)
1. **Java JDK 17 or 21 (Temurin):** https://adoptium.net/temurin/releases/ (`replay.py` compiles `Replay.java` with `javac`).
2. **MARS 4.5 (`Mars4_5.jar`):** https://github.com/dpetersanderson/MARS/releases/tag/MARS%2Bv.4.5  
   Verify SHA-256 matches `ac340b676ba2b62246b9df77e62f81ad4447bcfd329ab539716bcd09950b7096`.
3. **QtSpim 9.1.24:** https://sourceforge.net/projects/spimsimulator/files/ (Windows + interactive desktop + PowerShell required for `Extension/` UIA workers).

## Optional LaTeX Compilation (`paper/`)
Install TeX Live or MiKTeX with `graphicx`, `booktabs`, `amsmath`, `url`, and `fontenc`. `IEEEtran.cls` (v1.8b) is bundled inside `paper/`. Always compile inside a temporary copy so `paper/MIPS_IEEE_Balanced.pdf` is never overwritten.
