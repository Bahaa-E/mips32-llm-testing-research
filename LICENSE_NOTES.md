# License and Third-Party Terms Notes

## Unresolved Repository-Wide Licensing Status

**No blanket open-source license (MIT, Apache 2.0, GPL, etc.) has been assigned to this repository as a whole.** Assigning a repository-wide license requires explicit authorization from all five project authors and confirmation against applicable Nile University course policy and third-party API terms. Until resolved, all team-authored artifacts remain provided solely for academic review, evaluation, and non-commercial reproducibility.

## Third-Party Notices & Model Output Terms

- **Team code, benchmark tasks, harness, analysis scripts, figures, presentation, and paper:** Provided for academic review and reproducibility under course policy (Nile University, ECE342 Computer Organization, Fall 2026). No separate commercial license is granted unless specified by the authors.
- **Commercial model outputs (OpenAI GPT-6.3 chat UI, Google `gemini-3.1-flash-lite`):** Subject to each provider's Terms of Service. Model weights are closed/proprietary. Outputs are archived solely for non-commercial academic verification and reproducibility. Accessing a model through a hosted service does not establish weight licensing or redistribution rights in outputs.
- **Open-weight model outputs via hosted APIs:**
  - Cohere `command-a-03-2025`: **CC-BY-NC 4.0** (non-commercial research and educational use only).
  - Qwen `qwen/qwen4-35b-a3b`: **Apache 2.0**.
  - Because outputs were obtained via hosted APIs, local weight checksums are not pinned.
- **Simulators (referenced externally, not bundled in this repository):**
  - **MARS 4.5** (Vollmar & Sanderson, 2006): distributed under the MARS academic license (`Mars4_5.jar`).
  - **QtSpim 9.1.24 / SPIM** (Larus): distributed under the BSD license.
- **IEEE LaTeX class:** `paper/IEEEtran.cls` (v1.8b) is included under LPPL as published by IEEE/CTAN.
- **Python packages (`requirements.txt`):** Installed separately from PyPI under their respective upstream licenses (`matplotlib`, `numpy`, `openpyxl`, `pillow`, `pypdf`, `pypdfium2`, `python-pptx`, `reportlab`).
