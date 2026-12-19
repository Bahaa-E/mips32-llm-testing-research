# Installation Guide

## Core Offline Verification (Minimal Setup)
Requires **Python 3.10+** only (no Java, QtSpim, or API keys needed):
```bash
git clone https://github.com/Bahaa-E/mips32-llm-testing-research.git
cd mips32-llm-testing-research
python -m pip install -r requirements.txt
python -B verify.py
```

## Optional External Simulators (Live Replay Only)
1. **Java (Temurin 17 or 21 JRE/JDK):** https://adoptium.net/temurin/releases/  
   On Windows: `winget install EclipseAdoptium.Temurin.21.JRE`
2. **MARS 4.5 (`Mars4_5.jar`):** https://github.com/dpetersanderson/MARS/releases/tag/MARS%2Bv.4.5  
   Verify SHA-256 matches `ac340b676ba2b62246b9df77e62f81ad4447bcfd329ab539716bcd09950b7096`.
3. **QtSpim 9.1.24:** https://sourceforge.net/projects/spimsimulator/files/  
   Download `QtSpim_9.1.24_Windows.msi` (Windows) or platform package.
4. **LaTeX (`pdflatex`):** TeX Live or MiKTeX (`IEEEtran.cls` v1.8b is bundled in `Paper_Source/`).
