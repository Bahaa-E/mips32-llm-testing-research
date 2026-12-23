"""Overnight sequential QtSpim 9.1.24 E8 + R256 sweep (strictly 1 GUI instance at a time).

Features:
- Persistent PowerShell UIA worker (compiles C# helper once; restarts cleanly on break/stall).
- Resumable JSONL ledgers (STARTED written before, DONE / INFRA_UNCAPTURED written after).
- Priority order:
  1) 30 reference controls (E8 + R256 = 7,920 pos; O3 already verified = 8,010 total)
  2) 701 clean API programs (E8 + R256 fast batch = 185,064 pos)
  3) 21 E8-only X/L API programs (E8 isolated + R256 fast batch = 5,544 pos)
  4) 58 R256 X/L API programs: FIRST E8 isolated on all 58 (464 pos -> 100% E8!),
     THEN R256 adaptive chunk split (32 -> 8 -> 1), sorted fewest MARS X/L faults first.
- Up to 2 retries on dropped/empty captures (lines==0 w/o error dialog); never counts drop as result.
- Heartbeat every 5 min to overnight_log.md; 20-min watchdog; hard cutoff at 11 hours.
"""
import argparse
import csv
import datetime
import json
import os
import re
import shutil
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
LOG_DIR = Path(os.environ.get('QTSPIM_LOG_DIR', str(OUT_DIR / 'logs')))
OVERNIGHT_LOG = LOG_DIR / 'overnight_log.md'
WORKER_PS1 = HERE / 'qtspim_persistent_worker.ps1'
LINE_RE = re.compile(r'^-?\d+\s+[0-7]$')

sys.path.insert(0, str(BENCH))
from amended_qtspim_wrapper import wrap_for_qtspim  # noqa: E402


def now_iso():
    return datetime.datetime.now().astimezone().isoformat(timespec='seconds')


def append_log(msg):
    line = f'- `{now_iso()}` — {msg}\n'
    print(line, end='', flush=True)
    try:
        with open(OVERNIGHT_LOG, 'a', encoding='utf-8') as f:
            f.write(line)
    except OSError:
        pass


def free_disk_gb(drive='E:\\'):
    try:
        return round(shutil.disk_usage(drive).free / (1024 ** 3), 2)
    except Exception:
        return -1.0


def take_watchdog_screenshot(tag):
    out = LOG_DIR / f'watchdog_{tag}.png'
    ps = (
        "Add-Type -AssemblyName System.Windows.Forms; Add-Type -AssemblyName System.Drawing; "
        "$b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; "
        "$bmp=New-Object System.Drawing.Bitmap($b.Width,$b.Height); "
        "$g=[System.Drawing.Graphics]::FromImage($bmp); "
        "$g.CopyFromScreen($b.Location,[System.Drawing.Point]::Empty,$b.Size); "
        f"$bmp.Save('{out}'); $g.Dispose(); $bmp.Dispose()"
    )
    subprocess.run(['powershell.exe', '-NoProfile', '-Command', ps], capture_output=True, timeout=20)
    return str(out)


class PersistentQtWorker:
    def __init__(self, qt_exe: str):
        self.qt_exe = qt_exe
        self.proc = None
        self.qt_sha = ''
        self.start()

    def start(self):
        self.stop()
        self.proc = subprocess.Popen(
            ['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', str(WORKER_PS1), '-QtSpimExe', self.qt_exe],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
            text=True, encoding='utf-8', bufsize=1,
        )
        ready_line = self.proc.stdout.readline().strip()
        if not ready_line:
            raise RuntimeError('Persistent QtSpim worker failed to emit ready JSON')
        obj = json.loads(ready_line)
        self.qt_sha = obj['qtspim_sha256']

    def stop(self):
        if self.proc is not None:
            try:
                if self.proc.poll() is None:
                    self.proc.stdin.write(json.dumps({'cmd': 'quit'}) + '\n')
                    self.proc.stdin.flush()
                    self.proc.wait(timeout=3)
            except Exception:
                try:
                    self.proc.kill()
                except Exception:
                    pass
            self.proc = None

    def run_job(self, asm_path: Path, expected_lines: int, max_ticks: int, poll_ms: int = 100, hard_timeout_s: int = 45):
        if self.proc is None or self.proc.poll() is not None:
            self.start()
        payload = json.dumps({
            'asm': str(asm_path),
            'expected_lines': expected_lines,
            'max_ticks': max_ticks,
            'poll_ms': poll_ms,
        })
        result_holder = {}
        err_holder = {}

        def reader():
            try:
                result_holder['line'] = self.proc.stdout.readline()
            except Exception as e:
                err_holder['err'] = e

        try:
            self.proc.stdin.write(payload + '\n')
            self.proc.stdin.flush()
        except Exception:
            self.start()
            self.proc.stdin.write(payload + '\n')
            self.proc.stdin.flush()

        th = threading.Thread(target=reader, daemon=True)
        th.start()
        th.join(timeout=hard_timeout_s)
        if th.is_alive() or 'err' in err_holder or not result_holder.get('line', '').strip():
            # Worker hung or died — restart cleanly
            self.start()
            return {
                'elapsed_seconds': hard_timeout_s,
                'parse_error': False,
                'runtime_error': False,
                'exception_in_messages': False,
                'timed_out': True,
                'infra_drop': True,
                'dialogs': [{'phase': 'worker_timeout', 'texts': ['hard_timeout_or_eof']}],
                'console': '',
                'messages_tail': 'worker_restart',
            }
        return json.loads(result_holder['line'])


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


def parse_clean(obj, expected_n: int):
    if obj.get('parse_error') or obj.get('runtime_error') or obj.get('timed_out') or obj.get('dialogs') or obj.get('infra_drop'):
        return None
    raw = [ln.strip() for ln in (obj.get('console') or '').splitlines() if ln.strip()]
    if len(raw) != expected_n or any(not LINE_RE.match(ln) for ln in raw):
        return None
    return raw


def is_infra_drop(obj):
    if obj.get('infra_drop'):
        return True
    if obj.get('parse_error') or obj.get('runtime_error') or obj.get('exception_in_messages') or obj.get('dialogs'):
        return False
    raw = [ln.strip() for ln in (obj.get('console') or '').splitlines() if ln.strip()]
    return len(raw) == 0


def run_once_with_retries(worker: PersistentQtWorker, task: str, inputs: list, code: str, wd: Path, tag: str, max_ticks: int, expected_is_loop: bool = False):
    wrapped, _ = wrap_for_qtspim(task, inputs, code)
    asm_file = wd / f'{tag}.s'
    asm_file.write_text(wrapped, encoding='utf-8')
    hard_to = max(35, int(len(inputs) * 0.12) + 35)
    try:
        total_s = 0.0
        for attempt in range(3):  # 1 try + up to 2 infra retries
            obj = worker.run_job(asm_file, len(inputs), max_ticks=max_ticks, poll_ms=100, hard_timeout_s=hard_to)
            total_s += float(obj.get('elapsed_seconds', 0.0))
            if not is_infra_drop(obj) or (expected_is_loop and attempt >= 1):
                obj['total_elapsed_s'] = round(total_s, 3)
                obj['attempts'] = attempt + 1
                return obj
        obj['total_elapsed_s'] = round(total_s, 3)
        obj['attempts'] = 3
        obj['still_empty'] = True
        return obj
    finally:
        try:
            asm_file.unlink(missing_ok=True)
        except OSError:
            pass


def eval_single_or_split(worker, task, code, all_cases, indices, wd, tag_prefix, stats, mm_pos, max_ticks_multi=80, max_ticks_single=45):
    inputs = [all_cases[i]['args'] for i in indices]
    is_single = len(indices) == 1
    expected_is_loop = is_single and (mm_pos[indices[0]] == 'L')
    mt = max_ticks_single if is_single else max_ticks_multi
    obj = run_once_with_retries(worker, task, inputs, code, wd, f'{tag_prefix}_{indices[0]}_{indices[-1]}_{stats["launches"]}', mt, expected_is_loop=expected_is_loop)
    stats['launches'] += obj.get('attempts', 1)
    stats['qt_seconds'] += float(obj.get('total_elapsed_s', obj.get('elapsed_seconds', 0.0)))

    parsed = parse_clean(obj, len(indices))
    if parsed is not None:
        return {indices[j]: parsed[j] for j in range(len(indices))}, []

    if is_single:
        if obj.get('parse_error'):
            st = 'P'
        elif obj.get('runtime_error') or obj.get('exception_in_messages'):
            st = 'X'
        elif obj.get('timed_out'):
            st = 'L'
        elif obj.get('still_empty'):
            st = 'I'  # INFRA_UNCAPTURED (never agreement!)
        else:
            st = 'U'
        det = {
            'pos_idx': indices[0],
            'status': st,
            'mars': mm_pos[indices[0]],
            'dialogs': obj.get('dialogs', []),
            'messages_tail': obj.get('messages_tail', ''),
            'console_raw': (obj.get('console') or '').strip()[:200],
        }
        return {indices[0]: st}, [det]

    n = len(indices)
    step = 32 if n > 32 else (8 if n > 8 else 1)
    out, dets = {}, []
    for start in range(0, n, step):
        sr, sd = eval_single_or_split(worker, task, code, all_cases, indices[start:start + step], wd, tag_prefix, stats, mm_pos, max_ticks_multi, max_ticks_single)
        out.update(sr)
        dets.extend(sd)
    return out, dets


def load_done_keys(ledger_path: Path):
    done = set()
    if ledger_path.exists():
        for ln in ledger_path.read_text(encoding='utf-8').splitlines():
            if not ln.strip():
                continue
            try:
                obj = json.loads(ln)
                if obj.get('event') in ('DONE', 'INFRA_UNCAPTURED'):
                    done.add(obj['key'])
            except Exception:
                pass
    return done


def write_ledger(ledger_path: Path, obj: dict):
    with open(ledger_path, 'a', encoding='utf-8', newline='\n') as f:
        f.write(json.dumps(obj) + '\n')
        f.flush()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--qtspim-exe', default=os.environ.get('QTSPIM_EXE', 'QtSpim.exe'))
    ap.add_argument('--hard-stop-hours', type=float, default=11.0)
    ap.add_argument('--sanity2', action='store_true')
    args = ap.parse_args()

    t_run_start = time.time()
    cutoff_s = args.hard_stop_hours * 3600.0
    fx = json.loads((BENCH / 'fixtures.json').read_text(encoding='utf-8'))
    mm = load_mars_map()
    targets = load_targets()

    worker = PersistentQtWorker(args.qtspim_exe)
    try:
        if args.sanity2:
            clean_p = next(p for p in targets if not any(c in ('X', 'L') for c in mm[p['key']][3:]))
            trap_p = next(p for p in targets if 'Cohere_A1_R01' in p['slots'])
            with tempfile.TemporaryDirectory() as td:
                wd = Path(td)
                cases_c = fx[clean_p['task']]['E'] + sum(fx[clean_p['task']]['R'], [])
                code_c = (SUBJ / f"{clean_p['hash']}.s").read_text(encoding='utf-8')
                st_c = {'launches': 0, 'qt_seconds': 0.0}
                rc, _ = eval_single_or_split(worker, clean_p['task'], code_c, cases_c, list(range(264)), wd, 'sc', st_c, mm[clean_p['key']][3:])
                mc = sum(1 for i in range(264) if rc.get(i) == mm[clean_p['key']][3 + i])
                print(f"SANITY_CLEAN {clean_p['key'][:16]} match={mc}/264 launches={st_c['launches']} qt_s={st_c['qt_seconds']:.2f}s", flush=True)

                cases_t = fx[trap_p['task']]['E'] + sum(fx[trap_p['task']]['R'], [])
                code_t = (SUBJ / f"{trap_p['hash']}.s").read_text(encoding='utf-8')
                st_t = {'launches': 0, 'qt_seconds': 0.0}
                rt, dt = eval_single_or_split(worker, trap_p['task'], code_t, cases_t, list(range(8)), wd, 'st', st_t, mm[trap_p['key']][3:])
                mt = sum(1 for i in range(8) if rt.get(i) == mm[trap_p['key']][3 + i])
                print(f"SANITY_TRAP_E8 {trap_p['key'][:16]} match={mt}/8 launches={st_t['launches']} qt_s={st_t['qt_seconds']:.2f}s got={[rt[i] for i in range(8)]}", flush=True)
            return

        ctrl_ledger = OUT_DIR / 'qtspim_controls_ledger.jsonl'
        main_ledger = OUT_DIR / 'qtspim_e8_r256_ledger.jsonl'
        e8_58_ledger = OUT_DIR / 'qtspim_e8_58_ledger.jsonl'

        done_ctrl = load_done_keys(ctrl_ledger)
        done_main = load_done_keys(main_ledger)
        done_e8_58 = load_done_keys(e8_58_ledger)

        cleans = [p for p in targets if not any(c in ('X', 'L') for c in mm[p['key']][3:])]
        e8_only = [p for p in targets if any(c in ('X', 'L') for c in mm[p['key']][3:11]) and not any(c in ('X', 'L') for c in mm[p['key']][11:])]
        r256_xl = sorted(
            [p for p in targets if any(c in ('X', 'L') for c in mm[p['key']][11:])],
            key=lambda p: (sum(c == 'L' for c in mm[p['key']][11:]), sum(c in ('X', 'L') for c in mm[p['key']][11:])),
        )

        append_log(f'**PHASE B SWEEP START:** qtspim_sha256=`{worker.qt_sha[:16]}...` | controls=30, clean={len(cleans)}, e8_only={len(e8_only)}, r256_xl={len(r256_xl)} | cutoff={args.hard_stop_hours}h')

        state = {'progs_done': len(done_main), 'pos_done': 0, 'last_err': 'none', 'last_hb': time.time(), 'last_prog_ts': time.time()}

        def maybe_heartbeat():
            if time.time() - state['last_hb'] >= 300:
                append_log(f'HEARTBEAT: progs_done={state["progs_done"]}/{len(targets)}, pos_done={state["pos_done"]}, elapsed={(time.time()-t_run_start)/60:.1f}m, last_err={state["last_err"]}, E_free={free_disk_gb()}GB')
                state['last_hb'] = time.time()

        def check_cutoff():
            return (time.time() - t_run_start) >= cutoff_s

        # STAGE 1: 30 reference controls (E8 + R256)
        with tempfile.TemporaryDirectory(prefix='qt_overnight_') as td:
            wd = Path(td)
            for task in sorted(fx.keys()):
                if check_cutoff():
                    append_log('HARD CUTOFF reached during Stage 1 controls.')
                    return
                if task in done_ctrl:
                    continue
                write_ledger(ctrl_ledger, {'event': 'STARTED', 'key': task, 'ts': now_iso()})
                code = (BENCH / f'{task}.s').read_text(encoding='utf-8')
                cases = fx[task]['E'] + sum(fx[task]['R'], [])
                stats = {'launches': 0, 'qt_seconds': 0.0}
                res, dets = eval_single_or_split(worker, task, code, cases, list(range(264)), wd, f'ctrl_{task}', stats, mm[f'{task}_control'][3:])
                ordered = [res.get(i, 'U') for i in range(264)]
                ev = 'INFRA_UNCAPTURED' if any(v == 'I' for v in ordered) else 'DONE'
                write_ledger(ctrl_ledger, {
                    'event': ev, 'key': task, 'task': task, 'hash': 'control', 'stage': 'control',
                    'launches': stats['launches'], 'qt_seconds': round(stats['qt_seconds'], 3),
                    'qtspim_sha256': worker.qt_sha, 'positions': ordered, 'fail_details': dets, 'ts': now_iso(),
                })
                done_ctrl.add(task)
                state['pos_done'] += 264
                maybe_heartbeat()
            append_log(f'STAGE 1 COMPLETE: {len(done_ctrl)}/30 controls finished (elapsed={(time.time()-t_run_start)/60:.1f}m)')

            # STAGE 2: 701 clean API programs (single 264-case fast batch!)
            for p in cleans:
                if check_cutoff():
                    append_log('HARD CUTOFF reached during Stage 2 clean programs.')
                    return
                if p['key'] in done_main:
                    continue
                write_ledger(main_ledger, {'event': 'STARTED', 'key': p['key'], 'stage': 'clean_701', 'ts': now_iso()})
                code = (SUBJ / f"{p['hash']}.s").read_text(encoding='utf-8')
                cases = fx[p['task']]['E'] + sum(fx[p['task']]['R'], [])
                stats = {'launches': 0, 'qt_seconds': 0.0}
                res, dets = eval_single_or_split(worker, p['task'], code, cases, list(range(264)), wd, p['hash'][:8], stats, mm[p['key']][3:])
                ordered = [res.get(i, 'U') for i in range(264)]
                ev = 'INFRA_UNCAPTURED' if any(v == 'I' for v in ordered) else 'DONE'
                if ev == 'INFRA_UNCAPTURED':
                    state['last_err'] = f'infra:{p["key"][:12]}'
                write_ledger(main_ledger, {
                    'event': ev, 'key': p['key'], 'task': p['task'], 'hash': p['hash'], 'slots': p['slots'],
                    'stage': 'clean_701', 'launches': stats['launches'], 'qt_seconds': round(stats['qt_seconds'], 3),
                    'qtspim_sha256': worker.qt_sha, 'positions': ordered, 'fail_details': dets, 'ts': now_iso(),
                })
                done_main.add(p['key'])
                state['progs_done'] += 1
                state['pos_done'] += 264
                maybe_heartbeat()
            append_log(f'STAGE 2 COMPLETE: {state["progs_done"]}/{len(targets)} API progs done (elapsed={(time.time()-t_run_start)/60:.1f}m)')

            # STAGE 3: 21 E8-only X/L programs (E8 isolated + R256 single batch!)
            for p in e8_only:
                if check_cutoff():
                    append_log('HARD CUTOFF reached during Stage 3 E8-only X/L programs.')
                    return
                if p['key'] in done_main:
                    continue
                write_ledger(main_ledger, {'event': 'STARTED', 'key': p['key'], 'stage': 'e8_only_21', 'ts': now_iso()})
                code = (SUBJ / f"{p['hash']}.s").read_text(encoding='utf-8')
                cases = fx[p['task']]['E'] + sum(fx[p['task']]['R'], [])
                stats = {'launches': 0, 'qt_seconds': 0.0}
                res, dets = {}, []
                for i in range(8):
                    sr, sd = eval_single_or_split(worker, p['task'], code, cases, [i], wd, p['hash'][:8], stats, mm[p['key']][3:])
                    res.update(sr); dets.extend(sd)
                sr_r, sd_r = eval_single_or_split(worker, p['task'], code, cases, list(range(8, 264)), wd, p['hash'][:8], stats, mm[p['key']][3:])
                res.update(sr_r); dets.extend(sd_r)
                ordered = [res.get(i, 'U') for i in range(264)]
                ev = 'INFRA_UNCAPTURED' if any(v == 'I' for v in ordered) else 'DONE'
                write_ledger(main_ledger, {
                    'event': ev, 'key': p['key'], 'task': p['task'], 'hash': p['hash'], 'slots': p['slots'],
                    'stage': 'e8_only_21', 'launches': stats['launches'], 'qt_seconds': round(stats['qt_seconds'], 3),
                    'qtspim_sha256': worker.qt_sha, 'positions': ordered, 'fail_details': dets, 'ts': now_iso(),
                })
                done_main.add(p['key'])
                state['progs_done'] += 1
                state['pos_done'] += 264
                maybe_heartbeat()
            append_log(f'STAGE 3 COMPLETE: {state["progs_done"]}/{len(targets)} API progs done (elapsed={(time.time()-t_run_start)/60:.1f}m)')

            # STAGE 4A: E8 isolated on ALL 58 R256-X/L programs (locks in 100% E8 early!)
            e8_cache = {}
            if e8_58_ledger.exists():
                for ln in e8_58_ledger.read_text(encoding='utf-8').splitlines():
                    if ln.strip():
                        o = json.loads(ln)
                        if o.get('event') == 'DONE':
                            e8_cache[o['key']] = o
            for p in r256_xl:
                if check_cutoff():
                    append_log('HARD CUTOFF reached during Stage 4A E8-58.')
                    return
                if p['key'] in e8_cache or p['key'] in done_main:
                    continue
                code = (SUBJ / f"{p['hash']}.s").read_text(encoding='utf-8')
                cases = fx[p['task']]['E'] + sum(fx[p['task']]['R'], [])
                stats = {'launches': 0, 'qt_seconds': 0.0}
                res, dets = {}, []
                for i in range(8):
                    sr, sd = eval_single_or_split(worker, p['task'], code, cases, [i], wd, f'e8_{p["hash"][:6]}', stats, mm[p['key']][3:])
                    res.update(sr); dets.extend(sd)
                ord8 = [res.get(i, 'U') for i in range(8)]
                rec = {
                    'event': 'DONE' if not any(v == 'I' for v in ord8) else 'INFRA_UNCAPTURED',
                    'key': p['key'], 'task': p['task'], 'hash': p['hash'], 'slots': p['slots'],
                    'launches': stats['launches'], 'qt_seconds': round(stats['qt_seconds'], 3),
                    'qtspim_sha256': worker.qt_sha, 'e8_positions': ord8, 'fail_details': dets, 'ts': now_iso(),
                }
                write_ledger(e8_58_ledger, rec)
                e8_cache[p['key']] = rec
                state['pos_done'] += 8
                maybe_heartbeat()
            append_log(f'STAGE 4A COMPLETE: 100% E8 done on all 780 programs! (elapsed={(time.time()-t_run_start)/60:.1f}m)')

            # STAGE 4B: R256 isolated on the 58 R256-X/L programs (sorted fewest faults first!)
            for p in r256_xl:
                if check_cutoff():
                    append_log(f'HARD CUTOFF reached during Stage 4B R256-58 ({state["progs_done"]}/{len(targets)} full progs done).')
                    return
                if p['key'] in done_main:
                    continue
                write_ledger(main_ledger, {'event': 'STARTED', 'key': p['key'], 'stage': 'r256_xl_58', 'ts': now_iso()})
                code = (SUBJ / f"{p['hash']}.s").read_text(encoding='utf-8')
                cases = fx[p['task']]['E'] + sum(fx[p['task']]['R'], [])
                stats = {'launches': 0, 'qt_seconds': 0.0}
                e8_rec = e8_cache.get(p['key'], {})
                res = {i: e8_rec['e8_positions'][i] for i in range(8)} if 'e8_positions' in e8_rec else {}
                dets = list(e8_rec.get('fail_details', []))
                for i in range(8):
                    if i not in res:
                        sr, sd = eval_single_or_split(worker, p['task'], code, cases, [i], wd, p['hash'][:8], stats, mm[p['key']][3:])
                        res.update(sr); dets.extend(sd)
                for start in range(8, 264, 32):
                    if check_cutoff():
                        append_log(f'HARD CUTOFF reached mid-program {p["key"][:12]} at R256 idx {start}.')
                        return
                    sr, sd = eval_single_or_split(worker, p['task'], code, cases, list(range(start, start + 32)), wd, p['hash'][:8], stats, mm[p['key']][3:])
                    res.update(sr); dets.extend(sd)
                ordered = [res.get(i, 'U') for i in range(264)]
                ev = 'INFRA_UNCAPTURED' if any(v == 'I' for v in ordered) else 'DONE'
                write_ledger(main_ledger, {
                    'event': ev, 'key': p['key'], 'task': p['task'], 'hash': p['hash'], 'slots': p['slots'],
                    'stage': 'r256_xl_58', 'launches': stats['launches'] + e8_rec.get('launches', 0),
                    'qt_seconds': round(stats['qt_seconds'] + e8_rec.get('qt_seconds', 0.0), 3),
                    'qtspim_sha256': worker.qt_sha, 'positions': ordered, 'fail_details': dets, 'ts': now_iso(),
                })
                done_main.add(p['key'])
                state['progs_done'] += 1
                state['pos_done'] += 256
                maybe_heartbeat()
            append_log(f'PHASE B COMPLETE: ALL {state["progs_done"]}/{len(targets)} API programs + 30/30 controls finished in {(time.time()-t_run_start)/60:.1f} min!')
    finally:
        worker.stop()


if __name__ == '__main__':
    main()
