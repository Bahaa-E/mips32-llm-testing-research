"""Amendment #1: Native QtSpim 9.1.24 wrapper using whitespace-separated `.word` lists
in the data block (SPIM parser requirement) and asserting 100% byte-identity of every
wrapped subject's `probe:` procedure bytes.
"""
import hashlib
import sys
from pathlib import Path
import os

BENCH_DIR = Path(__file__).resolve().parent
if str(BENCH_DIR) not in sys.path:
    sys.path.insert(0, str(BENCH_DIR))
from harness import source, flat  # noqa: E402


def wrap_for_qtspim(task: str, inputs_list: list, subject_code: str) -> tuple[str, dict]:
    """Wrap `subject_code` with `harness.source(task, ...)` and embed `inputs_list`
    as SPIM-compatible whitespace-separated `.word` directives.
    Asserts `probe:` bytes in the emitted file are 100% byte-identical to `subject_code`.
    """
    subject_norm = subject_code.rstrip("\r\n") + "\n"
    wrapped = source(task, subject_norm)
    words = [len(inputs_list)] + [x for q in inputs_list for x in flat(task, q)]
    dat = "replay_input:\n" + "".join(
        ".word " + " ".join(str(x) for x in words[i : i + 8]) + "\n"
        for i in range(0, len(words), 8)
    )
    wrapped = wrapped.replace(".data\n", ".data\n.align 2\n" + dat + "replay_cursor: .word 0\n", 1)
    wrapped = wrapped.replace("main:\n", "main:\nla $t8,replay_input\nsw $t8,replay_cursor\n", 1)
    wrapped = wrapped.replace(
        "li $v0,5\nsyscall",
        "lw $t8,replay_cursor\nlw $v0,0($t8)\naddiu $t8,$t8,4\nsw $t8,replay_cursor",
    )

    # Programmatic byte-identity check: suffix after driver's `h_exit:`/`lowmul` header must match subject_norm identically.
    marker = "\nprobe:\n" if "\nprobe:\n" in wrapped else ("probe:\n" if wrapped.startswith("probe:\n") else None)
    # Use exact splice boundary from harness.source
    base_len = len(source(task, ""))
    emitted_subject = wrapped[-len(subject_norm) :]
    assert emitted_subject == subject_norm, (
        f"Subject probe: bytes altered by wrapper for {task}: "
        f"{hashlib.sha256(emitted_subject.encode('utf-8')).hexdigest()} != "
        f"{hashlib.sha256(subject_norm.encode('utf-8')).hexdigest()}"
    )
    # Also ensure comma-separated `.word` does not appear in replay_input
    assert "replay_input:\n" in wrapped and "," not in wrapped.split("replay_input:\n", 1)[1].split("replay_cursor:", 1)[0]

    meta = {
        "task": task,
        "num_inputs": len(inputs_list),
        "subject_sha256": hashlib.sha256(subject_norm.encode("utf-8")).hexdigest(),
        "wrapped_sha256": hashlib.sha256(wrapped.encode("utf-8")).hexdigest(),
        "probe_byte_identical": True,
        "header_bytes": base_len,
    }
    return wrapped, meta
