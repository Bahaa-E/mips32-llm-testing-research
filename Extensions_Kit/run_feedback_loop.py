"""Skeleton 3-round iterative feedback/repair runner for full Project 5 parity.
NOTE: This script is an UNEXECUTED template. No feedback rounds were run in v1-v3.
Provide your own OpenAI-compatible API endpoint/key via env vars and local Mars4_5.jar / QtSpim.
"""
import argparse, json, os, subprocess
from pathlib import Path

def call_llm(messages, model, base_url, api_key):
    raise NotImplementedError('Wire up your provider HTTP client using OPENAI_API_KEY / endpoint.')

def run_mars(asm_path, mars_jar, stdin_text):
    proc = subprocess.run(['java', '-jar', mars_jar, 'nc', 'sm', asm_path],
                          input=stdin_text, text=True, capture_output=True, timeout=10)
    return proc.returncode, proc.stdout, proc.stderr

def pass_after_feedback(records, max_round=3):
    """Compute cumulative pass@1 and pass-after-round-k rates (k=1..3)."""
    n = len(records)
    return {f'pass_round_{k}': sum(1 for r in records if r['passed_round'] is not None and r['passed_round'] <= k) / n
            for k in range(0, max_round + 1)}

if __name__ == '__main__':
    print('Template ready. See Extensions_Kit/README.md for execution steps.')
