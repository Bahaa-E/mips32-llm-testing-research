"""Generate reproducible supplementary analyses from archived measurements.
Outputs (inside Source_Code/results/ and ../Evidence/):
  - bug_taxonomy_slots.csv    (all 682 failing/rejected API slots)
  - bug_taxonomy_summary.csv  (Project 5 categories + counts + verified examples)
  - model_x_family.csv        (Model x Family pass@1 matrix; pass-after-feedback = N/A)
  - qt_asymmetry.csv          (full 14-row QtSpim vs MARS cross-tabulation)
  - delay_model.csv           (30 reference procedures, textbook 800 ps single-cycle model)
  - delay_summary.csv         (per-condition/family static summary across 1,565 full-bank passers)
  - ../Evidence/Bug_Taxonomy.csv (evidence ledger copy of the 682 failing API slots)
No network calls, hosted API calls, or simulator reruns are needed.
"""
import csv
import json
import os
import re
from collections import Counter, defaultdict
from pathlib import Path

os.chdir(Path(__file__).resolve().parent)

MODEL_META = {
    'GPT_Light':  ('GPT-6.3 (Light)',          'Commercial (closed-weight)', 'Chat batch (shared ctx)'),
    'GPT_Medium': ('GPT-6.3 (Medium)',         'Commercial (closed-weight)', 'Chat batch (shared ctx)'),
    'GPT_High':   ('GPT-6.3 (High)',           'Commercial (closed-weight)', 'Chat batch (shared ctx)'),
    'Gemini':     ('gemini-3.1-flash-lite',    'Commercial (closed-weight)', 'Google Gemini API'),
    'Cohere':     ('command-a-03-2025',        'Open-weight (CC-BY-NC 4.0)', 'Cohere API'),
    'Q4096':      ('qwen/qwen4-35b-a3b (4k)',  'Open-weight (Apache 2.0)',   'NVIDIA API (thinking on)'),
    'Q8192':      ('qwen/qwen4-35b-a3b (8k)',  'Open-weight (Apache 2.0)',   'NVIDIA API (thinking on)'),
    'Qoff':       ('qwen/qwen4-35b-a3b (off)', 'Open-weight (Apache 2.0)',   'NVIDIA API (thinking off)'),
}

VERIFIED_OVERRIDES = {
    # Verified directly by line-by-line source inspection & simulator captures
    'Cohere_A1_R05': ('Syntax / assembler error', 'Operand type / reserved $at', 'verified_source_audit',
                      'Uses $at and immediate operand rejected by MARS'),
    'Q4096_L1_R06':  ('Syntax / assembler error', 'RISC-V mnemonic (srli)', 'verified_source_audit',
                      'Uses RISC-V "srli" instead of MIPS "srl"'),
    'Qoff_L6_R09':   ('Syntax / assembler error', 'Duplicate label (p_loop)', 'verified_source_audit',
                      'Defines label p_loop twice'),
    'Q8192_V3_R03':  ('Syntax / assembler error', 'Missing symbol (probe)', 'verified_source_audit',
                      'Entry label probe not found in symbol table'),
    'Cohere_P5_R01': ('Syntax / assembler error', 'Operand count/format (lw)', 'verified_source_audit',
                      'Malformed lw operand syntax'),
    'Cohere_A2_R04': ('Semantic / logic error (wrong word)', 'Wrong shift cancels /2', 'verified_source_audit',
                      'sll by 1 then srl by 1 yields 18 instead of 9 for (13,5)'),
    'Cohere_L3_R10': ('Infinite loop / step limit', 'Quotient left in LO', 'verified_source_audit',
                      'div followed only by mfhi leaves loop var unchanged'),
    'Cohere_P4_R01': ('$s register not saved', 'Unsaved $s0, $s1', 'verified_source_audit',
                      'Overwrites $s0 and $s1 without prologue save/restore'),
    'Cohere_P4_R02': ('Calling-convention / helper-clobber', 'Live args across jal', 'verified_source_audit',
                      'Holds live state in $a registers clobbered by helper'),
    'Cohere_P6_R01': ('Calling-convention / helper-clobber', 'Helper clobbers $a1 -> count', 'verified_source_audit',
                      'Compares loop index against $a1 clobbered by lowmul'),
    'Qoff_V5_R04':   ('Stack misuse', 'Frame overwritten by array copy', 'verified_source_audit',
                      'Saves $s0-$s7 at 0($sp)..28($sp), then copies array to 0($sp)'),
    'Qoff_L3_R04':   ('$s register not saved', 'Unsaved $s2', 'verified_source_audit',
                      'Saves $s0,$s1 but writes li $s2,1 without saving $s2'),
    'Qoff_R2_R09':   ('$ra not saved', 'Overwrites $ra via jal p_carry', 'verified_source_audit',
                      'Copies $ra to $v1, calls jal p_carry, returns via overwritten $ra'),
    'Q8192_P3_R01':  ('Calling-convention / helper-clobber', 'Assumes $a2 is fn pointer', 'verified_source_audit',
                      'jalr $s2 uses $a2 (0 in MARS; envp=0x7fffe570 in QtSpim)'),
    'Gemini_L2_R04': ('Stack misuse', 'Uninitialized stack byte (lb)', 'verified_source_audit',
                      'Allocates stack LUT, stores at +8($sp), reads 0($sp) via lb (0 vs 56)'),
    'Cohere_V6_R03': ('Off-by-one loop', 'Reads 1 word past array end', 'verified_source_audit',
                      'Branches while remaining count >= 0; MARS=17 vs QtSpim=21'),
    'Cohere_V6_R04': ('Off-by-one loop', 'Reads 1 word past array end', 'verified_source_audit',
                      'Byte-identical to Cohere_V6_R03; MARS=17 vs QtSpim=21'),
    'Cohere_V6_R09': ('Off-by-one loop', 'Reads 1 word past array end', 'verified_source_audit',
                      'Off-by-one loop reads past array end; MARS=17 vs QtSpim=21'),
    'Q4096_P6_R09':  ('Off-by-one loop', 'Reads 1 word past array end', 'verified_source_audit',
                      'Increments index before scaling (i+1)*4; MARS=19 vs QtSpim=31'),
    'Q4096_R6_R09':  ('Off-by-one loop', 'Reads 1 word past array end', 'verified_source_audit',
                      'Outer loop reaches i=n-1 with j=n; MARS=7 vs QtSpim=3'),
    'Qoff_R6_R10':   ('Off-by-one loop', 'Reads 1 word past array end', 'verified_source_audit',
                      'Outer loop reaches i=n-1 with j=n; MARS=7 vs QtSpim=3'),
    'Q8192_L3_R01':  ('Semantic / logic error (wrong word)', 'Zero bypasses digit increment', 'verified_source_audit',
                      'Returns 0 instead of 1 on E1 (x=0); missed by all 32 random groups'),
    'Q8192_R3_R08':  ('Semantic / logic error (wrong word)', 'Run counter never reset', 'verified_source_audit',
                      'Returns 7 instead of 2 on R0 pos 1; caught by 32/32 random groups'),
    'Cohere_L3_R08': ('Exception (trapping add/sub/neg)', 'Verified: neg INT_MIN overflow trap', 'verified_source_audit',
                      'neg $s0,$s0 expands to sub $s0,$zero,$s0; traps on E7 (-2147483648)'),
    'Q4096_L6_R07':  ('Exception (trapping add/sub/neg)', 'Verified: neg INT_MIN overflow trap', 'verified_source_audit',
                      'neg $t0,$t0 expands to sub $t0,$zero,$t0; traps on E7 (-2147483648)'),
    'Qoff_P2_R04':   ('Stack misuse', 'Verified: restores $fp before $ra + unsaved $s0-$s2', 'verified_source_audit',
                      'lw $fp,0($fp) then lw $ra,4($fp) reads garbage; $s0-$s2 never saved'),
    'Qoff_P2_R06':   ('Stack misuse', 'Verified: $fp/$ra order + missing $sp+8 + unsaved $s3-$s5', 'verified_source_audit',
                      'lw $fp,0($fp) before lw $ra,4($fp), move $sp,$fp omits +8, $s3-$s5 unsaved'),
    'Qoff_P2_R10':   ('Stack misuse', 'Verified: missing $sp+8 + unsaved $s0-$s2', 'verified_source_audit',
                      'addu $sp,$fp,0 omits +8 (and caused QtSpim stack-view hang); $s0-$s2 unsaved'),
    'Cohere_A1_R01': ('Exception (trapping add/sub/neg)', 'Verified: trapping add on INT_MAX+1', 'verified_source_audit',
                      'Uses signed add instead of addu; traps on E1 [2147483647,1]'),
}

def strip_comments(txt):
    return [l.split('#')[0].strip() for l in txt.splitlines() if l.split('#')[0].strip()]

def static_profile(path):
    txt = Path(path).read_text(encoding='utf-8', errors='replace')
    lines = strip_comments(txt)
    # Count instructions (exclude pure labels and directives)
    instrs = []
    for l in lines:
        if l.startswith('.'): continue
        l = re.sub(r'^[A-Za-z_][A-Za-z0-9_]*:\s*', '', l).strip()
        if l: instrs.append(l)
    n_total = len(instrs)
    ops = [re.split(r'[\s,]+', x)[0].lower() for x in instrs]
    n_nop = sum(1 for o in ops if o == 'nop')
    n_eff = n_total - n_nop  # DelayedBranches=false excludes delay-slot nops
    n_load = sum(1 for o in ops if o in ('lw','lb','lbu','lh','lhu','lwl','lwr'))
    n_store = sum(1 for o in ops if o in ('sw','sb','sh','swl','swr'))
    n_br = sum(1 for o in ops if o in ('beq','bne','bgez','bgtz','blez','bltz','beqz','bnez','blt','ble','bgt','bge','b','j','jr','jal','jalr','bltu','bleu','bgtu','bgeu'))
    n_muldiv = sum(1 for o in ops if o in ('mult','multu','mul','div','divu','mfhi','mflo','mthi','mtlo'))
    n_alu_shift = n_eff - n_load - n_store - n_br - n_muldiv
    code = '\n'.join(lines)
    # Stack/register diagnostics (fixing subu/sub as well as addiu/addi!)
    written_s, saved_s = set(), set()
    for l in instrs:
        m = re.match(r'([a-z]+)\s+(.*)', l)
        if not m: continue
        op, rest = m.group(1), m.group(2)
        if op == 'sw':
            ms = re.match(r'(\$s[0-7])\s*,\s*[^(]*\(\$sp\)', rest)
            if ms: saved_s.add(ms.group(1))
        elif op not in ('beq','bne','blez','bgtz','bltz','bgez','blt','ble','bgt','bge','beqz','bnez','jr','j','jal','jalr','nop','sb','sh','sw','mult','multu','div','divu','mtlo','mthi','bltu','bleu','bgtu','bgeu'):
            md = re.match(r'(\$s[0-7])\b', rest)
            if md: written_s.add(md.group(1))
    unsaved_s = sorted(written_s - saved_s)
    has_jal = bool(re.search(r'\b(jal|jalr)\b', code))
    saves_ra = bool(re.search(r'\bsw\s+\$ra\b', code))
    unsaved_ra = has_jal and not saves_ra
    sp_deltas = []
    for op, val in re.findall(r'\b(addiu?|addu|subu?)\s+\$sp\s*,\s*\$sp\s*,\s*(-?\d+)', code):
        v = int(val)
        sp_deltas.append(-v if op.startswith('sub') else v)
    # Handle multiple clean return paths (e.g., [-8, +8, +8]) so they are not flagged as imbalanced
    pos_d = [d for d in sp_deltas if d > 0]
    neg_d = [d for d in sp_deltas if d < 0]
    multi_ret_ok = (len(neg_d) == 1 and len(pos_d) >= 1 and all(p == -neg_d[0] for p in pos_d))
    sp_imbal = bool(sp_deltas) and sum(sp_deltas) != 0 and not multi_ret_ok
    sp_unaligned = any(d % 8 != 0 for d in sp_deltas)
    neg_alloc = min(sp_deltas) if sp_deltas else 0
    stack_oob = False
    if neg_alloc < 0:
        frame = -neg_alloc
        for off in re.findall(r'\b(?:sw|lw|sb|lb|lbu|sh|lh|lhu)\s+\$\w+\s*,\s*(-?\d+)\(\$sp\)', code):
            o = int(off)
            if o < 0 or o >= frame:
                stack_oob = True
    # Detect stack-frame self-clobber (e.g., copying array onto 0($sp) where $s/$ra saved)
    saved_sp_offs = set(int(o) for o in re.findall(r'\bsw\s+\$(?:s[0-7]|ra|fp)\s*,\s*(\d+)\(\$sp\)', code))
    has_trap_arith = bool(re.search(r'\b(add|addi|sub|neg)\b', code))
    byte_half = sorted(set(re.findall(r'\b(lb|lbu|lh|lhu|sb|sh)\b', code)))
    has_syscall = bool(re.search(r'\bsyscall\b', code))
    return {
        'n_total': n_total, 'n_nop': n_nop, 'n_eff': n_eff,
        'n_load': n_load, 'n_store': n_store, 'n_br': n_br,
        'n_muldiv': n_muldiv, 'n_alu_shift': n_alu_shift,
        'unsaved_s': unsaved_s, 'unsaved_ra': unsaved_ra,
        'sp_deltas': sp_deltas, 'sp_imbal': sp_imbal,
        'sp_unaligned': sp_unaligned, 'stack_oob': stack_oob,
        'has_trap_arith': has_trap_arith, 'byte_half': byte_half,
        'has_syscall': has_syscall, 'has_jal': has_jal,
    }

slots = list(csv.DictReader(open('results/slots.csv', encoding='utf-8')))
aerr = {(r['task'], r['hash']): r['error'] for r in csv.DictReader(open('results/assembly_errors.csv', encoding='utf-8'))}
qt_api = {r['slot']: r for r in csv.DictReader(open('results/qt_api.csv', encoding='utf-8'))}
mars_map = {}
for line in open('results/mars.tsv', encoding='utf-8'):
    k, st, v = line.rstrip('\n').split('\t')
    mars_map[k] = (st, v)

def mask_bits(task, h, sl):
    st, v = mars_map.get(f'{task}_{h}', ('', ''))
    if st != 'OK': return set()
    bits = set()
    for it in v.split(',')[sl]:
        parts = it.strip().split()
        if len(parts) == 2 and parts[1].isdigit():
            m = int(parts[1])
            if m & 1: bits.add('ABI')
            if m & 2: bits.add('RO_MEM')
            if m & 4: bits.add('HELPER_CNT')
    return bits

# --- 1. BUG TAXONOMY ACROSS ALL 682 FAILING/REJECTED API SLOTS ---
tax_rows = []
for s in slots:
    if s['config'].startswith('GPT') or s['MARS'] == 'no source':
        continue
    full_pass = (s['ordinary'] == 'PPP' and s['targeted'] == 'PPPPPPPP' and s['random_groups_flagged'] == '0')
    if full_pass:
        continue
    slot, cfg, task, h = s['slot'], s['config'], s['task'], s['code_sha256']
    meta = MODEL_META[cfg]
    prof = static_profile(f'subjects/{h}.s')
    if s['MARS'] == 'rejected':
        stage = 'Assembly'
    elif s['ordinary'] != 'PPP':
        stage = 'Ordinary (O3)'
    elif s['targeted'] != 'PPPPPPPP':
        stage = 'Targeted (E8)'
    else:
        stage = 'Random (R256)'

    if slot in VERIFIED_OVERRIDES:
        cat, sub, basis, detail = VERIFIED_OVERRIDES[slot]
    elif stage == 'Assembly':
        msg = aerr.get((task, h), '')
        cat = 'Syntax / assembler error'
        basis = 'mars_diagnostic'
        if 'operand is of incorrect type' in msg: sub = 'Operand type error'
        elif 'not a recognized operator' in msg: sub = 'Unknown operator / mnemonic'
        elif 'not found in symbol table' in msg: sub = 'Missing symbol / label'
        elif 'already defined' in msg or 'duplicate' in msg.lower(): sub = 'Duplicate label'
        else: sub = 'Operand count or syntax error'
        detail = msg[:160]
    else:
        seq = s['ordinary'] if stage == 'Ordinary (O3)' else (s['targeted'] if stage == 'Targeted (E8)' else s['random'])
        if 'L' in seq:
            cat = 'Infinite loop / step limit'
            qst = qt_api.get(slot, {}).get('status', '')
            if prof['unsaved_ra']:
                cat = '$ra not saved'
                sub = 'jal/jalr without saving $ra'
                basis = 'structural_static'
            else:
                sub = f"MARS 8,192-step limit (QtSpim: {qst or 'N/A'})"
                basis = 'runtime_event_verified'
            detail = f"Stage={stage}; {sub}"
        elif 'X' in seq:
            if prof['unsaved_ra']:
                cat, sub, basis = '$ra not saved', 'jal/jalr without saving $ra', 'structural_static'
                detail = 'Calls helper without saving $ra'
            elif prof['sp_imbal'] or prof['stack_oob']:
                cat, sub, basis = 'Stack misuse', f"sp_deltas={prof['sp_deltas']}, oob={prof['stack_oob']}", 'structural_static'
                detail = sub
            elif task in ('P3','P4','P6') and prof['has_jal']:
                cat, sub, basis = 'Calling-convention / helper-clobber', 'Exception in helper-calling task', 'runtime_event_structural'
                detail = f"Task {task} with external helper call raised exception at {stage}"
            elif prof['has_trap_arith'] and task[0] in ('A','V','P','L','R'):
                cat, sub, basis = 'Exception (trapping add/sub/neg)', 'Contains trapping add/addi/sub/neg (candidate)', 'structural_static'
                detail = f"Exception at {stage}; contains trapping add/addi/sub/neg (exact trap PC not isolated)"
            else:
                cat, sub, basis = 'Runtime exception (unresolved cause)', f'Exception at {stage}', 'runtime_event_unresolved'
                detail = f"Exception at {stage}; task={task}"
        elif 'M' in seq:
            sl = slice(0,3) if stage == 'Ordinary (O3)' else slice(3,11) if stage == 'Targeted (E8)' else slice(11,267)
            bits = mask_bits(task, h, sl)
            basis = 'runtime_mask_and_static'
            if 'ABI' in bits:
                if prof['sp_imbal'] or prof['sp_unaligned'] or prof['stack_oob']:
                    cat, sub = 'Stack misuse', f"ABI mask; sp_deltas={prof['sp_deltas']}, oob={prof['stack_oob']}"
                elif prof['unsaved_s']:
                    cat, sub = '$s register not saved', f"ABI mask; unsaved={','.join(prof['unsaved_s'])}"
                elif prof['unsaved_ra']:
                    cat, sub = '$ra not saved', 'ABI mask; jal without sw $ra'
                else:
                    cat, sub = 'Stack misuse', f"ABI mask={sorted(bits)} (check frame/fp/gp/sp restore)"
                detail = f"Mask={sorted(bits)}; {sub}"
            elif 'HELPER_CNT' in bits:
                cat, sub = 'Calling-convention / helper-clobber', f"Helper count mismatch (mask={sorted(bits)})"
                detail = sub
            elif 'RO_MEM' in bits:
                cat, sub = 'Read-only memory write', f"Modified input array (mask={sorted(bits)})"
                detail = sub
            else:
                cat, sub = 'Stack misuse', f"Mask={sorted(bits)}"
                detail = sub
        else:
            # Pure wrong word W
            if prof['sp_imbal'] or prof['stack_oob']:
                cat, sub, basis = 'Stack misuse', f"Wrong word; sp_deltas={prof['sp_deltas']}, oob={prof['stack_oob']}", 'structural_static'
                detail = sub
            elif prof['unsaved_s']:
                cat, sub, basis = 'Semantic / logic error (wrong word)', f"Wrong word (also unsaved {','.join(prof['unsaved_s'])})", 'runtime_event_unresolved'
                detail = sub
            else:
                cat, sub, basis = 'Semantic / logic error (wrong word)', f"Wrong output word, mask 0 ({stage})", 'runtime_event_unresolved'
                detail = sub

    # Multi-label secondary bug tag (captures co-occurring defects without double-counting primary!)
    raw_code = '\n'.join(strip_comments(Path(f'subjects/{h}.s').read_text(encoding='utf-8', errors='replace')))
    sec = []
    if slot == 'Qoff_A2_R07': sec.append('$ra not saved; j $ra syntax')
    if slot in ('Qoff_P2_R04', 'Qoff_P2_R06', 'Qoff_P2_R10'): sec.append('$s register not saved')
    if slot == 'Qoff_P2_R02': sec.append('$s register not saved')
    if slot == 'Qoff_P1_R01': sec.append('$s register not saved; $ra not saved')
    if slot == 'Cohere_A1_R05': sec.append('Uses reserved $at')
    if slot == 'Gemini_L2_R04': sec.append('Uses byte load (lb)')
    if slot == 'Cohere_P6_R01': sec.append('Helper call-count mismatch')
    if re.search(r'\b\$at\b', raw_code) and 'Uses reserved $at' not in sec: sec.append('Uses reserved $at')
    if prof['unsaved_s'] and cat != '$s register not saved' and not any('$s register' in z for z in sec):
        sec.append('$s register not saved (' + ','.join(prof['unsaved_s']) + ')')
    if prof['sp_unaligned'] and cat != 'Stack misuse':
        sec.append('Non-8-byte $sp delta')
    if prof['sp_imbal'] and cat != 'Stack misuse':
        sec.append('Unbalanced $sp delta')
    if prof['unsaved_ra'] and cat != '$ra not saved' and not any('$ra not saved' in z for z in sec):
        sec.append('$ra not saved')
    if re.search(r'\b(lb|lbu|lh|lhu|sb|sh)\b', raw_code) and not any('byte load' in z for z in sec):
        sec.append('Uses byte/halfword op')
    if prof['has_trap_arith'] and cat != 'Exception (trapping add/sub/neg)' and stage != 'Assembly':
        sec.append('Contains trapping add/addi/sub/neg')
    secondary = '; '.join(sec) if sec else 'None'

    tax_rows.append({
        'slot': slot,
        'config': cfg,
        'weight_access': meta[1],
        'task': task,
        'family': task[0],
        'stage': stage,
        'bug_class': cat,
        'secondary_bug_class': secondary,
        'sub_detail': sub,
        'classification_basis': basis,
        'evidence_note': detail,
        'code_sha256': h,
    })

assert len(tax_rows) == 682, f'Expected 682 failing API slots, got {len(tax_rows)}'

with open('results/bug_taxonomy_slots.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(tax_rows[0].keys()))
    w.writeheader(); w.writerows(tax_rows)
with open('../Evidence/Bug_Taxonomy.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(tax_rows[0].keys()))
    w.writeheader(); w.writerows(tax_rows)

# Taxonomy summary covering ALL Project 5 classes + extended classes
ORDER_CLASSES = [
    ('Syntax / assembler error',               'Syntax',                       'Cohere_A1_R05 / Q4096_L1_R06'),
    ('Semantic / logic error (wrong word)',    'Other (wrong output word)',    'Cohere_A2_R04 / Q8192_L3_R01 / Q8192_R3_R08'),
    ('Exception (trapping add/sub/neg)',       'Other (overflow trap)',  'Cohere_A1_R01 / L3_R08 / Q4096_L6_R07'),
    ('Infinite loop / step limit',             'Infinite loop',                'Cohere_L3_R10'),
    ('$s register not saved',                  '$s register not saved',        'Cohere_P4_R01 / Qoff_L3_R04'),
    ('Calling-convention / helper-clobber',    'Other (calling conv./helper)', 'Cohere_P4_R02 / Cohere_P6_R01 / Q8192_P3_R01'),
    ('$ra not saved',                          '$ra register not saved',       'Qoff_R2_R09 (and Qoff_A2_R07*)'),
    ('Stack misuse',                           'Stack misuse',                 'Qoff_V5_R04 / Gemini_L2_R04'),
    ('Off-by-one loop',                        'Off-by-one loop',              'Cohere_V6_R03 / Q4096_P6_R09 / Q4096_R6_R09'),
    ('Runtime exception (unresolved cause)',   'Other (unresolved exception)', 'None (0 remaining after INT_MIN audit)'),
    ('Wrong syscall',                          'Wrong syscall',                'N/A (syscalls forbidden by prompt; 0 occurrences)'),
    ('Wrong load/store width',                 'Wrong load/store width',       'N/A (word-only tasks; 1 lb in Gemini_L2_R04)'),
    ('Misaligned access',                      'Misaligned access',            'Not separately isolated in MARS (see QtSpim)'),
]
cnt = Counter(r['bug_class'] for r in tax_rows)
sum_rows = []
for cls, p5, ex in ORDER_CLASSES:
    c = cnt.get(cls, 0)
    sum_rows.append({
        'bug_class': cls,
        'project5_category': p5,
        'count': c,
        'pct_of_682': round(100.0 * c / 682.0, 2) if c else 0.0,
        'example_slot': ex,
        'note': 'N/A in task contract' if 'N/A' in ex else ('Not logged as separate MARS exception code' if c == 0 else 'Counted from 682 failing/rejected API slots'),
    })
with open('results/bug_taxonomy_summary.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(sum_rows[0].keys()))
    w.writeheader(); w.writerows(sum_rows)

# --- 2. MODEL x FAMILY PASS@1 MATRIX ---
CFGS = ['GPT_Light','GPT_Medium','GPT_High','Gemini','Cohere','Q4096','Q8192','Qoff']
FAMS = ['A','L','V','P','R']
mxf = []
def calc_row(label, meta_w, fam, sub):
    n = len(sub)
    ext = sum(1 for s in sub if s['MARS'] != 'no source')
    asm = sum(1 for s in sub if s['MARS'] == 'assembled')
    o3 = sum(1 for s in sub if s['ordinary'] == 'PPP')
    o11 = sum(1 for s in sub if s['ordinary'] + s['targeted'] == 'P'*11)
    full = sum(1 for s in sub if s['ordinary'] + s['targeted'] + s['random'] == 'P'*267)
    paired = sum(1 for s in sub if s['paired'] == 'True')
    tw = sum(1 for s in sub if s['paired'] == 'True' and 'W' in s['targeted'])
    rm = sum(int(s['random_groups_wrong']) for s in sub if s['paired'] == 'True') / 32.0
    return {
        'config': label,
        'weight_access': meta_w,
        'family': fam,
        'planned': n,
        'extracted': ext,
        'assembled': asm,
        'o3_pass': o3,
        'o3_e8_pass': o11,
        'full267_pass': full,
        'pass1_o3_pct': round(100.0 * o3 / n, 1),
        'pass1_o3_e8_pct': round(100.0 * o11 / n, 1),
        'pass1_full267_pct': round(100.0 * full / n, 1),
        'paired': paired,
        'target_wrong': tw,
        'random_mean': round(rm, 4),
        'prompt_level': 'Detailed only',
        'pass_after_feedback': 'N/A (not run)',
    }

for cfg in CFGS:
    for fm in FAMS:
        sub = [s for s in slots if s['config'] == cfg and s['task'][0] == fm]
        mxf.append(calc_row(cfg, MODEL_META[cfg][1], fm, sub))
for fm in FAMS:
    sub = [s for s in slots if not s['config'].startswith('GPT') and s['task'][0] == fm]
    mxf.append(calc_row('API_Subtotal', 'Mixed (2 comm / 2 open)', fm, sub))
for fm in FAMS:
    sub = [s for s in slots if s['task'][0] == fm]
    mxf.append(calc_row('All_Slots', 'All 8 conditions', fm, sub))

with open('results/model_x_family.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(mxf[0].keys()))
    w.writeheader(); w.writerows(mxf)

# --- 3. FULL 14-ROW QtSpim vs MARS CROSS-TABULATION ---
qt_rows = list(csv.DictReader(open('results/qt_api.csv', encoding='utf-8')))
slots_map = {s['slot']: s for s in slots}
ct = defaultdict(lambda: [0, set()])
for r in qt_rows:
    s = slots_map[r['slot']]
    qst = r['status']
    cmp_v = r['comparison']
    if s['MARS'] == 'rejected':
        mcat = 'mars_parse_rejected'
    else:
        o = s['ordinary']
        if len(o) == 3 and all(c in 'PMW' for c in o):
            mcat = 'mars_3_outputs'
        elif 'L' in o:
            mcat = 'mars_loop_L'
        elif 'X' in o:
            mcat = 'mars_exception_X'
        else:
            mcat = 'mars_other'
    ct[(qst, mcat, cmp_v)][0] += 1
    ct[(qst, mcat, cmp_v)][1].add((s['task'], r['hash']))

asym_rows = []
for (qst, mcat, cmp_v), (ns, us) in sorted(ct.items(), key=lambda x: -x[1][0]):
    note = ''
    if qst == 'parse_error' and mcat == 'mars_3_outputs': note = 'MARS accepted; QtSpim rejected ($at, neg imm, syntax)'
    elif mcat == 'mars_parse_rejected' and qst in ('pass','failed_test','runtime_error','timed_out'):
        note = 'MARS rejected; QtSpim parsed (incl. j $ra, 32-bit imm, reg-shift)'
    elif qst == 'failed_test' and cmp_v == 'difference': note = 'Both returned 3 outputs; values diverged (OOB/uninit)'
    elif qst == 'runtime_error' and mcat == 'mars_loop_L': note = 'MARS hit 8,192-step limit; QtSpim raised exception'
    elif qst == 'runtime_error' and mcat == 'mars_3_outputs': note = 'P3_dceece60f2ba ($a2=0 in MARS vs envp in QtSpim)'
    elif qst == 'failed_test' and mcat == 'mars_loop_L': note = 'P6_cca9110fdd9c (MARS limit vs QtSpim 641 4)'
    elif qst == 'pass' and cmp_v == 'match': note = 'Exact 3-case agreement (passing)'
    elif qst == 'failed_test' and cmp_v == 'match': note = 'Exact 3-case agreement (shared failure)'
    asym_rows.append({
        'qtspim_status': qst,
        'mars_category': mcat,
        'comparison': cmp_v,
        'unique_programs': len(us),
        'api_slots': ns,
        'interpretation': note,
    })
with open('results/qt_asymmetry.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(asym_rows[0].keys()))
    w.writeheader(); w.writerows(asym_rows)

# --- 4. EXPANDED TEXTBOOK SINGLE-CYCLE DELAY MODEL (800 ps period, P&H 5th ed.) ---
# Static body latency = n_eff * 0.8 ns (excluding unexecuted delay-slot nop with DelayedBranches=false).
# Note: illustrative single-cycle model; excludes loop iterations, pseudo-op expansions & mult/div hardware.
ref_rows = []
for p in sorted(Path('benchmark').glob('[ALVPR][1-6].s')):
    t = p.stem
    pr = static_profile(p)
    ref_rows.append({
        'task': t,
        'family': t[0],
        'total_lines': pr['n_total'],
        'delay_slot_nops': pr['n_nop'],
        'effective_static_instr': pr['n_eff'],
        'loads': pr['n_load'],
        'stores': pr['n_store'],
        'branches_jumps': pr['n_br'],
        'alu_shifts': pr['n_alu_shift'],
        'mul_div_ops': pr['n_muldiv'],
        'has_mul_div': pr['n_muldiv'] > 0,
        'static_body_ps': pr['n_eff'] * 800,
        'static_body_ns': round(pr['n_eff'] * 0.8, 2),
        'critical_path_ps': 800 if pr['n_load'] else (700 if pr['n_store'] else (600 if pr['n_alu_shift'] or pr['n_muldiv'] else 500)),
    })
with open('results/delay_model.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(ref_rows[0].keys()))
    w.writeheader(); w.writerows(ref_rows)

dsum = defaultdict(list)
for s in slots:
    if s['ordinary'] + s['targeted'] + s['random'] == 'P'*267:
        pr = static_profile(f"subjects/{s['code_sha256']}.s")
        dsum[(s['config'], 'ALL')].append(pr)
        dsum[(s['config'], s['task'][0])].append(pr)
dsum_rows = []
for cfg in CFGS:
    prs = dsum[(cfg, 'ALL')]
    if not prs: continue
    mean_eff = sum(p['n_eff'] for p in prs) / len(prs)
    mean_ldst = sum(p['n_load'] + p['n_store'] for p in prs) / len(prs)
    mean_br = sum(p['n_br'] for p in prs) / len(prs)
    pct_md = 100.0 * sum(1 for p in prs if p['n_muldiv'] > 0) / len(prs)
    dsum_rows.append({
        'config': cfg,
        'full_pass_n': len(prs),
        'mean_eff_instr': round(mean_eff, 2),
        'mean_static_ps': round(mean_eff * 800.0, 1),
        'mean_static_ns': round(mean_eff * 0.8, 2),
        'mean_loads_stores': round(mean_ldst, 2),
        'mean_branches_jumps': round(mean_br, 2),
        'pct_with_mul_div': round(pct_md, 1),
    })
with open('results/delay_summary.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(dsum_rows[0].keys()))
    w.writeheader(); w.writerows(dsum_rows)

print('=== BUG TAXONOMY SUMMARY (682 failing/rejected API slots) ===')
for r in sum_rows:
    print(f"  {r['bug_class']:40s} | {r['count']:3d} ({r['pct_of_682']:5.2f}%) | {r['example_slot']}")
print('\n=== CHECK SUM ===', sum(r['count'] for r in sum_rows))
print('\n=== QT ASYMMETRY (14 rows) ===')
for r in asym_rows:
    print(f"  {r['qtspim_status']:14s} | {r['mars_category']:20s} | {r['comparison']:10s} | u={r['unique_programs']:3d} | s={r['api_slots']:4d} | {r['interpretation']}")
print('\n=== MODEL x FAMILY (API + Full267 pass@1 %) ===')
for cfg in CFGS + ['API_Subtotal']:
    vals = [r['pass1_full267_pct'] for r in mxf if r['config']==cfg]
    print(f"  {cfg:13s}: A={vals[0]:5.1f}%  L={vals[1]:5.1f}%  V={vals[2]:5.1f}%  P={vals[3]:5.1f}%  R={vals[4]:5.1f}%")
print('\n=== DELAY MODEL SUMMARY (1,565 full passers, 800 ps single-cycle) ===')
for r in dsum_rows:
    print(f"  {r['config']:11s}: n={r['full_pass_n']:3d}, eff_instr={r['mean_eff_instr']:5.2f}, body={r['mean_static_ns']:5.2f} ns, ld/st={r['mean_loads_stores']:4.2f}, br/j={r['mean_branches_jumps']:4.2f}, mul/div={r['pct_with_mul_div']:4.1f}%")
print('\n=== REFERENCE 30 TASKS DELAY MODEL BY FAMILY ===')
for fm in FAMS:
    sub = [r for r in ref_rows if r['family']==fm]
    me = sum(r['effective_static_instr'] for r in sub)/len(sub)
    md = sum(1 for r in sub if r['has_mul_div'])
    print(f"  {fm}: mean_eff={me:5.2f} instr, mean_body={me*0.8:5.2f} ns, max_body={max(r['static_body_ns'] for r in sub):5.2f} ns, has_mul_div={md}/6")


# --- 5. DYNAMIC CYCLE DELAY MODEL (representative traced reference cases, P&H 5th ed.) ---
# Exact dynamic instruction counts verified from benchmark/*.s control flow (DelayedBranches=false).
# Includes sensitivity column charging 32 cycles per mult/div instruction (typical unpipelined multi-cycle).
dyn_rows = [
    {'task':'A6','family':'A','input_case':'any x (ref A6.s)','dynamic_instr':4,'loop_iters':0,'mul_div_exec':0,
     'single_cycle_ns_800ps':3.2,'multicycle_div32_ns':3.2,'notes':'Ref: andi, andi, subu, jr $ra (GPT Light A6 R01 = 3 instr / 2.4 ns)'},
    {'task':'A1','family':'A','input_case':'any (x, y) branchless','dynamic_instr':15,'loop_iters':0,'mul_div_exec':0,
     'single_cycle_ns_800ps':12.0,'multicycle_div32_ns':12.0,'notes':'Branchless saturating add using movz/movn (excl. nop)'},
    {'task':'L3','family':'L','input_case':'x=0 (or |x|<10)','dynamic_instr':7,'loop_iters':0,'mul_div_exec':0,
     'single_cycle_ns_800ps':5.6,'multicycle_div32_ns':5.6,'notes':'Fast-path return 1; 0 multu executed'},
    {'task':'L3','family':'L','input_case':'x=42 (2 digits)','dynamic_instr':17,'loop_iters':1,'mul_div_exec':1,
     'single_cycle_ns_800ps':13.6,'multicycle_div32_ns':38.4,'notes':'Magic-const multu (1 iter); 32-cyc mult sensitivity = 38.4 ns'},
    {'task':'L3','family':'L','input_case':'x=1000000 (7 digits)','dynamic_instr':52,'loop_iters':6,'mul_div_exec':6,
     'single_cycle_ns_800ps':41.6,'multicycle_div32_ns':190.4,'notes':'Magic-const multu (6 iters); 32-cyc mult sensitivity = 190.4 ns'},
    {'task':'V1','family':'V','input_case':'n=0 (empty)','dynamic_instr':3,'loop_iters':0,'mul_div_exec':0,
     'single_cycle_ns_800ps':2.4,'multicycle_div32_ns':2.4,'notes':'Early exit returning 0'},
    {'task':'V1','family':'V','input_case':'n=8','dynamic_instr':43,'loop_iters':8,'mul_div_exec':0,
     'single_cycle_ns_800ps':34.4,'multicycle_div32_ns':34.4,'notes':'2 preamble + 8x5 loop + jr $ra (no mult/div)'},
    {'task':'V1','family':'V','input_case':'n=16 (max)','dynamic_instr':83,'loop_iters':16,'mul_div_exec':0,
     'single_cycle_ns_800ps':66.4,'multicycle_div32_ns':66.4,'notes':'Linear scaling with array length n'},
    {'task':'P3','family':'P','input_case':'n=8 (probe body only)','dynamic_instr':65,'loop_iters':8,'mul_div_exec':0,
     'single_cycle_ns_800ps':52.0,'multicycle_div32_ns':52.0,'notes':'Body only; +176 instr for 8x harness magnitude stub = 241 (192.8 ns)'},
]
# Verify single_cycle_ns_800ps and multicycle_div32_ns formula consistency
for r in dyn_rows:
    assert abs(r['single_cycle_ns_800ps'] - round(r['dynamic_instr']*0.8, 1)) < 1e-6
    r['multicycle_div32_ns'] = round(((r['dynamic_instr'] - r['mul_div_exec']) + r['mul_div_exec']*32) * 0.8, 1)
with open('results/dynamic_delay_model.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(dyn_rows[0].keys()))
    w.writeheader(); w.writerows(dyn_rows)

# --- 6. LITERATURE SEARCH LOG (exact documented queries, 2026-12-19) ---
lit_rows = [
    {'date_utc':'2026-12-19','database':'arXiv / IEEE / Web index','year_range':'2024-2026',
     'query':'LLM generated MIPS assembly correctness benchmark bugs error analysis 2024 2025 2026 arxiv IEEE',
     'key_papers_found':'QuArch (arXiv:2510.22087); REBENCH (arXiv:2604.27319); SuperCoder (arXiv:2505.11480)',
     'gap_confirmed':'No benchmark isolates MIPS32 first-attempt ABI masks + equal-budget test exposure + QtSpim vs MARS asymmetry'},
    {'date_utc':'2026-12-19','database':'arXiv / IEEE / Web index','year_range':'2023-2026',
     'query':'LLM assembly code generation RISC-V x86 bugs benchmark evaluation 2023 2024 2025 2026',
     'key_papers_found':'VecIntrinBench (arXiv:2511.18867); SuperCoder (arXiv:2505.11480)',
     'gap_confirmed':'Prior work targets x86->RISC-V migration or optimization rather than educational MIPS32 grading'},
    {'date_utc':'2026-12-19','database':'arXiv / IEEE / Web index','year_range':'2024-2026',
     'query':'"LLM" "assembly" "debug" OR "repair" OR "iterative feedback" benchmark 2024 2025 2026 arxiv IEEE',
     'key_papers_found':'FeedbackEval (arXiv:2504.06939); InspectCoder (arXiv:2510.18327)',
     'gap_confirmed':'Iterative repair benchmarks evaluate Python/Java repos, not MIPS32 simulator feedback loops'},
    {'date_utc':'2026-12-19','database':'arXiv / HuggingFace / Web index','year_range':'2023-2026',
     'query':'"LLM-based" "x86" OR "ARM" OR "RISC-V" assembly generation error taxonomy 2023 2024 2025 2026',
     'key_papers_found':'Cross-ISA taxonomy syntheses; formal Z3/emulator-feedback patterns',
     'gap_confirmed':'No exhaustive slot-level MIPS32 bug taxonomy across 682 failing API calls found'},
]
with open('results/literature_search_log.csv', 'w', newline='', encoding='utf-8') as f:
    w = csv.DictWriter(f, fieldnames=list(lit_rows[0].keys()))
    w.writeheader(); w.writerows(lit_rows)
