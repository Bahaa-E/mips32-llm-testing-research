"""Resumable, PID-isolated QtSpim 9.1.24 runner for E8 + R256 on the 780 unique API programs
(843 API slots) that passed O3 in BOTH MARS 4.5 and QtSpim 9.1.24.

Two-tier exact evaluation (zero cross-case contamination):
- Fast path: wrap all 264 inputs (E8 + R256) in one .s file (ExpectedLines=264).
  Accepts ONLY when parse_error=False, runtime_error=False, timed_out=False, dialogs=[],
  and console has exactly 264 valid `<int> <0-7>` lines.
- Isolation fallback:
  - E8: 8 single-case runs (1 input/launch).
  - R256: recursive chunk split (32 -> 8 -> 1) so every single X/L/value is isolated.
"""
import argparse
import concurrent.futures
import csv
import hashlib
import json
import os
import random
import re
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
BENCH = REPO / 'Source_Code/benchmark'
SUBJ = REPO / 'Source_Code/subjects'
RES = REPO / 'Source_Code/results'
OUT_DIR = HERE / 'results'
OUT_DIR.mkdir(parents=True, exist_ok=True)

sys.path.insert(0, str(BENCH))
from amended_qtspim_wrapper import wrap_for_qtspim  # noqa: E402

WORKER_PS1 = HERE / 'qtspim_worker.ps1'
LINE_RE = re.compile(r'^-?\d+\s+[0-7]$')


def load_targets():
    with open(RES / 'qt_api.csv', encoding='utf-8') as f:
        qt_api = list(csv.DictReader(f))
    both = [r for r in qt_api if r['status'] == 'pass' and r['comparison'] == 'match']
    by_prog = {}
    for r in both:
        task = r['file'].split('_')[0]
        h = r['hash']
        key = f'{task}_{h}'
        if key not in by_prog:
            by_prog[key] = {'key': key, 'task': task, 'hash': h, 'slots': []}
        by_prog[key]['slots'].append(r['slot'])
    return sorted(by_prog.values(), key=lambda x: x['key'])


def load_mars_map():
    mm = {}
    for line in (RES / 'mars.tsv').read_text(encoding='utf-8').splitlines():
        parts = line.split('\t')
        if parts[1] == 'OK':
            mm[parts[0]] = parts[2].split(',')
    return mm


def run_qt_once(qt_exe: str, task: str, inputs: list, code: str, work_dir: Path, tag: str, max_ticks: int):
    wrapped, _ = wrap_for_qtspim(task, inputs, code)
    asm_file = work_dir / f'{tag}.s'
    asm_file.write_text(wrapped, encoding='utf-8')
    cmd = [
        'powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass',
        '-File', str(WORKER_PS1),
        '-AsmPath', str(asm_file),
        '-QtSpimExe', qt_exe,
        '-ExpectedLines', str(len(inputs)),
        '-MaxPollTicks', str(max_ticks),
    ]
    hard_timeout = max(35, int(len(inputs) * 0.15) + 40)
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=hard_timeout)
        stdout = (proc.stdout or '').strip()
        # Take last JSON line
        jline = stdout.splitlines()[-1] if stdout else ''
        obj = json.loads(jline)
    except Exception as exc:
        obj = {
            'elapsed_seconds': hard_timeout,
            'parse_error': False,
            'runtime_error': False,
            'exception_in_messages': False,
            'timed_out': True,
            'ran_invoked': False,
            'dialogs': [{'phase': 'harness', 'texts': [str(exc)]}],
            'console': '',
            'messages_tail': str(exc)[:300],
        }
    finally:
        try:
            asm_file.unlink(missing_ok=True)
        except OSError:
            pass
    return obj


def parse_console(obj, expected_n: int):
    if obj.get('parse_error') or obj.get('runtime_error') or obj.get('timed_out') or obj.get('dialogs'):
        return None
    raw_lines = [ln.strip() for ln in (obj.get('console') or '').splitlines() if ln.strip()]
    if len(raw_lines) != expected_n:
        return None
    if any(not LINE_RE.match(ln) for ln in raw_lines):
        return None
    return raw_lines


def classify_single_failure(obj):
    if obj.get('parse_error'):
        return 'P'
    if obj.get('runtime_error') or obj.get('exception_in_messages'):
        return 'X'
    if obj.get('timed_out'):
        return 'L'
    return 'U'


def eval_range(qt_exe, task, code, all_cases, indices, work_dir, prog_tag, stats, max_ticks_multi, max_ticks_single):
    inputs = [all_cases[i]['args'] for i in indices]
    is_single = len(indices) == 1
    # Give single-case runs a generous but bounded poll budget (45 * 0.15s ~ 6.75s, matching MARS 8192-step loops)
    mt = max_ticks_single if is_single else max_ticks_multi
    tag = f'{prog_tag}_{indices[0]}_{indices[-1]}_{stats["launches"]}'
    obj = run_qt_once(qt_exe, task, inputs, code, work_dir, tag, mt)
    stats['launches'] += 1
    stats['qt_seconds'] += float(obj.get('elapsed_seconds', 0.0))

    parsed = parse_console(obj, len(indices))
    if parsed is not None:
        return {indices[j]: parsed[j] for j in range(len(indices))}, []

    if is_single:
        code_ch = classify_single_failure(obj)
        detail = {
            'pos_idx': indices[0],
            'status': code_ch,
            'dialogs': obj.get('dialogs', []),
            'messages_tail': obj.get('messages_tail', ''),
            'console_raw': (obj.get('console') or '').strip()[:200],
        }
        return {indices[0]: code_ch}, [detail]

    # Split range to isolate fault
    n = len(indices)
    if n > 32:
        step = 32
    elif n > 8:
        step = 8
    else:
        step = 1
    out = {}
    details = []
    for start in range(0, n, step):
        sub_idx = indices[start:start + step]
        sub_res, sub_det = eval_range(qt_exe, task, code, all_cases, sub_idx, work_dir, prog_tag, stats, max_ticks_multi, max_ticks_single)
        out.update(sub_res)
        details.extend(sub_det)
    return out, details


def evaluate_program(prog, fx, qt_exe, qt_sha, max_ticks_multi=70, max_ticks_single=40, mode='all'):
    t0 = time.time()
    task = prog['task']
    h = prog['hash']
    code = (SUBJ / f'{h}.s').read_text(encoding='utf-8')
    e_cases = fx[task]['E']
    r_cases = sum(fx[task]['R'], [])
    all_cases = e_cases + r_cases  # 8 + 256 = 264 positions (indices 0..7 E8, 8..263 R256)
    stats = {'launches': 0, 'qt_seconds': 0.0}
    results = {}
    fail_details = []
    path_taken = 'fast_264'

    with tempfile.TemporaryDirectory(prefix=f'qt_{task}_') as td:
        wd = Path(td)
        if mode == 'e8_only':
            path_taken = 'e8_only'
            res_e, det_e = eval_range(qt_exe, task, code, all_cases, list(range(8)), wd, h[:8], stats, max_ticks_multi, max_ticks_single)
            results.update(res_e)
            fail_details.extend(det_e)
        else:
            # Fast path: all 264 in one launch
            fast_obj = run_qt_once(qt_exe, task, [c['args'] for c in all_cases], code, wd, f'{h[:8]}_all', max_ticks_multi)
            stats['launches'] += 1
            stats['qt_seconds'] += float(fast_obj.get('elapsed_seconds', 0.0))
            parsed = parse_console(fast_obj, 264)
            if parsed is not None:
                results = {i: parsed[i] for i in range(264)}
            else:
                path_taken = 'isolated_fallback'
                # E8 isolated individually
                for i in range(8):
                    sub_r, sub_d = eval_range(qt_exe, task, code, all_cases, [i], wd, h[:8], stats, max_ticks_multi, max_ticks_single)
                    results.update(sub_r)
                    fail_details.extend(sub_d)
                # R256 split hierarchically (256 -> 32 -> 8 -> 1)
                for start in range(8, 264, 32):
                    sub_r, sub_d = eval_range(qt_exe, task, code, all_cases, list(range(start, start + 32)), wd, h[:8], stats, max_ticks_multi, max_ticks_single)
                    results.update(sub_r)
                    fail_details.extend(sub_d)

    ordered = [results.get(i, 'U') for i in range(8 if mode == 'e8_only' else 264)]
    wall_s = round(time.time() - t0, 3)
    return {
        'key': prog['key'],
        'task': task,
        'hash': h,
        'slots': prog['slots'],
        'mode': mode,
        'path_taken': path_taken,
        'launches': stats['launches'],
        'qt_seconds': round(stats['qt_seconds'], 3),
        'wall_seconds': wall_s,
        'qtspim_sha256': qt_sha,
        'positions': ordered,
        'fail_details': fail_details,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--qtspim-exe', required=True)
    ap.add_argument('--ledger', default=str(OUT_DIR / 'qtspim_e8_r256_ledger.jsonl'))
    ap.add_argument('--workers', type=int, default=6)
    ap.add_argument('--mode', choices=['all', 'e8_only'], default='all')
    ap.add_argument('--subset-file', default='')
    ap.add_argument('--benchmark20', action='store_true')
    ap.add_argument('--sanity2', action='store_true')
    args = ap.parse_args()

    qt_exe = str(Path(args.qtspim_exe).resolve())
    qt_sha = hashlib.sha256(Path(qt_exe).read_bytes()).hexdigest()
    fx = json.loads((BENCH / 'fixtures.json').read_text(encoding='utf-8'))
    targets = load_targets()
    mm = load_mars_map()

    if args.sanity2:
        clean_p = next(p for p in targets if not any(c in ('X', 'L') for c in mm[p['key']][3:]))
        trap_p = next(p for p in targets if 'Cohere_A1_R01' in p['slots'])
        for p in (clean_p, trap_p):
            rec = evaluate_program(p, fx, qt_exe, qt_sha, mode=args.mode)
            mars_pos = mm[p['key']][3:11] if args.mode == 'e8_only' else mm[p['key']][3:]
            matches = sum(1 for a, b in zip(rec['positions'], mars_pos) if a == b)
            print(f"SANITY {p['key']} slots={p['slots']} path={rec['path_taken']} launches={rec['launches']} wall={rec['wall_seconds']}s match={matches}/{len(mars_pos)}")
            if rec['fail_details']:
                print('  fail_details[:2]:', rec['fail_details'][:2])
            if matches != len(mars_pos):
                diffs = [(i, mars_pos[i], rec['positions'][i]) for i in range(len(mars_pos)) if mars_pos[i] != rec['positions'][i]]
                print('  diffs[:5]:', diffs[:5])
        return

    if args.benchmark20:
        rng = random.Random(342)
        cleans = [p for p in targets if not any(c in ('X', 'L') for c in mm[p['key']][3:])]
        xonly = [p for p in targets if 'X' in mm[p['key']][3:] and 'L' not in mm[p['key']][3:]]
        has_l = [p for p in targets if 'L' in mm[p['key']][3:]]
        sample = rng.sample(cleans, 15) + rng.sample(xonly, 3) + rng.sample(has_l, 2)
        print(f'Populations: clean={len(cleans)}, x_only={len(xonly)}, has_L={len(has_l)} (total={len(targets)})')
        t_start = time.time()
        recs = []
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
            futs = [pool.submit(evaluate_program, p, fx, qt_exe, qt_sha, mode=args.mode) for p in sample]
            for fut in concurrent.futures.as_completed(futs):
                rec = fut.result()
                recs.append(rec)
                cls = 'has_L' if 'L' in mm[rec['key']][3:] else ('x_only' if 'X' in mm[rec['key']][3:] else 'clean')
                print(f"  [{len(recs):2d}/20] {rec['key'][:16]} cls={cls:6s} path={rec['path_taken']:17s} launches={rec['launches']:3d} wall={rec['wall_seconds']:6.2f}s qt_s={rec['qt_seconds']:6.2f}s", flush=True)
        total_wall = time.time() - t_start
        by_cls = {'clean': [], 'x_only': [], 'has_L': []}
        for rec in recs:
            cls = 'has_L' if 'L' in mm[rec['key']][3:] else ('x_only' if 'X' in mm[rec['key']][3:] else 'clean')
            by_cls[cls].append(rec)
        out_json = OUT_DIR / 'qtspim_benchmark20.json'
        summary = {
            'workers': args.workers,
            'qtspim_sha256': qt_sha,
            'pop_counts': {'clean': len(cleans), 'x_only': len(xonly), 'has_L': len(has_l), 'total': len(targets)},
            'batch20_wall_seconds': round(total_wall, 2),
            'by_class': {
                k: {
                    'n': len(v),
                    'mean_wall_s': round(sum(r['wall_seconds'] for r in v) / len(v), 2),
                    'mean_qt_s': round(sum(r['qt_seconds'] for r in v) / len(v), 2),
                    'mean_launches': round(sum(r['launches'] for r in v) / len(v), 2),
                }
                for k, v in by_cls.items()
            },
        }
        proj_sum_qt_s = sum(summary['by_class'][k]['mean_qt_s'] * summary['pop_counts'][k] for k in by_cls)
        # Parallel efficiency factor (~0.75-0.85 for 6 GUI processes; report both ideal 6x and conservative 4.5x)
        summary['projected_serial_min'] = round(proj_sum_qt_s / 60.0, 1)
        summary['projected_6w_ideal_min'] = round(proj_sum_qt_s / 60.0 / args.workers, 1)
        summary['projected_6w_conservative_min'] = round(proj_sum_qt_s / 60.0 / (args.workers * 0.7), 1)
        out_json.write_text(json.dumps(summary, indent=2), encoding='utf-8')
        print(json.dumps(summary, indent=2))
        return

    if args.subset_file:
        allow = set(json.loads(Path(args.subset_file).read_text(encoding='utf-8')))
        targets = [p for p in targets if p['key'] in allow]

    ledger_path = Path(args.ledger)
    done = set()
    if ledger_path.exists():
        for line in ledger_path.read_text(encoding='utf-8').splitlines():
            if line.strip():
                try:
                    done.add(json.loads(line)['key'])
                except Exception:
                    pass
    pending = [p for p in targets if p['key'] not in done]
    print(f'Targets: {len(targets)}, already done: {len(done)}, pending: {len(pending)}, workers: {args.workers}, mode: {args.mode}', flush=True)
    if not pending:
        return

    lock = threading.Lock()
    completed = 0
    t_start = time.time()
    with open(ledger_path, 'a', encoding='utf-8', newline='\n') as lf:
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
            futs = {pool.submit(evaluate_program, p, fx, qt_exe, qt_sha, mode=args.mode): p for p in pending}
            for fut in concurrent.futures.as_completed(futs):
                rec = fut.result()
                with lock:
                    lf.write(json.dumps(rec) + '\n')
                    lf.flush()
                    completed += 1
                    if completed % 20 == 0 or completed == len(pending):
                        el = time.time() - t_start
                        rate = completed / el if el > 0 else 0
                        eta = (len(pending) - completed) / rate / 60.0 if rate > 0 else 0
                        print(f'[{completed}/{len(pending)}] elapsed={el/60:.1f}m rate={rate*60:.1f}/m ETA={eta:.1f}m last={rec["key"][:12]}({rec["path_taken"]})', flush=True)


if __name__ == '__main__':
    main()
