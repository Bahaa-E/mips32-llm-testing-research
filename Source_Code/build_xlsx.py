"""Build upgraded MIPS_Results.xlsx with:
- Original 25 worksheets preserved in exact order (verify.py compatible)
- 6 new worksheets: Model_x_Family, Bug_Taxonomy, Bug_Ledger, Qt_Asymmetry, Delay_Model, Charts
- Real live Excel formulas (with cached <v> values) across Overview, API_families, Model_x_Family,
  Qt_summary, Bug_Taxonomy, and Delay_Model
- 4 real native OOXML charts anchored on the Charts dashboard sheet
- Note on Assembly sheet explaining 106 unique pairs vs 107 slot rejections
Standards-compliant ECMA-376 SpreadsheetML generated with Python stdlib only.
"""
import csv, json, os, zipfile, html
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent
SC = ROOT / 'Source_Code'
RES = SC / 'results'

def val(s):
    if s is None or s == '': return None
    try:
        return float(s) if ('.' in s or 'e' in s.lower()) else int(s)
    except Exception:
        return s

def read_csv(name):
    return list(csv.reader(open(RES / f'{name}.csv', encoding='utf-8')))

def parse_csv(name):
    return [[val(x) for x in r] for r in read_csv(name)]

# Column letter helper (1-indexed)
def col_let(n):
    s = ''
    while n > 0:
        n, r = divmod(n - 1, 26)
        s = chr(65 + r) + s
    return s

def is_num(v):
    return isinstance(v, (int, float)) and not isinstance(v, bool)

# Cell tuple: (value, formula_or_None, style_idx)
# Styles:
#   0 = default body
#   1 = header (navy fill, white bold)
#   2 = total/summary (light blue-gray fill, bold)
#   3 = percent 0.0%
#   4 = percent 0.0% bold (total)
#   5 = decimal 0.00
#   6 = decimal 0.00 bold
#   7 = integer #,##0
#   8 = integer #,##0 bold
#   9 = title (large navy bold)
#  10 = note (italic gray)
#  11 = section subheader (teal bold)

def mk_cell(v, f=None, st=0):
    return (v, f, st)

def wrap_plain(rows, header_style=1, num_style=0):
    out = []
    for i, r in enumerate(rows):
        if i == 0:
            out.append([mk_cell(x, None, header_style) for x in r])
        else:
            out.append([mk_cell(x, None, num_style if is_num(x) else 0) for x in r])
    return out

# --- Prepare all 31 sheets (sheets 1..25 keep exact original positions!) ---
sheets = []  # list of (name, rows_of_cells, col_widths_or_None)

# 1. Overview (live SUM formulas on row 10 = All, row 11 = API_Subtotal, + pass@1 % cols L..O)
ov_raw = parse_csv('summary')
ov_hdr = ['Condition','Planned','Assembled','Received','Nonempty','Extracted','Ordinary','All 11','Paired','Targeted','Random mean',
          'Assembled %','O3 pass@1','O3+E8 pass@1','Full 267 pass@1','Full 267 count','Model Type']
slots_dict = list(csv.DictReader(open(RES / 'slots.csv', encoding='utf-8')))
mtype = {
    'GPT_Light':'Commercial (Chat batch)',
    'GPT_Medium':'Commercial (Chat batch)',
    'GPT_High':'Commercial (Chat batch)',
    'Gemini':'Commercial (API)',
    'Cohere':'Open-weight (CC-BY-NC 4.0, API)',
    'Q4096':'Open-weight (Apache 2.0, API)',
    'Q8192':'Open-weight (Apache 2.0, API)',
    'Qoff':'Open-weight (Apache 2.0, API)',
}
ov_rows = [[mk_cell(h, None, 1) for h in ov_hdr]]
for idx, r in enumerate(ov_raw[1:9], start=2):  # rows 2..9 = 8 conditions
    cfg = r[0]
    full_n = sum(1 for x in slots_dict if x['config']==cfg and x['ordinary']+x['targeted']+x['random']=='P'*267)
    row = [mk_cell(cfg, None, 0)]
    for j, x in enumerate(r[1:], start=2):
        st = 5 if j == 11 else 7
        row.append(mk_cell(x, None, st))
    # Live rate formulas
    row.append(mk_cell(r[2]/r[1], f'C{idx}/B{idx}', 3))
    row.append(mk_cell(r[6]/r[1], f'G{idx}/B{idx}', 3))
    row.append(mk_cell(r[7]/r[1], f'H{idx}/B{idx}', 3))
    row.append(mk_cell(full_n/r[1], f'P{idx}/B{idx}', 3))
    row.append(mk_cell(full_n, None, 7))
    row.append(mk_cell(mtype[cfg], None, 0))
    ov_rows.append(row)

# Row 10 = All (EXACTLY matching verify.py row 10 cols B..K = [2400,2140,2398,2288,2247,1771,1581,1671,95,85.59375]!)
all_vals = ov_raw[9]
all_full = sum(1 for x in slots_dict if x['ordinary']+x['targeted']+x['random']=='P'*267)
r10 = [mk_cell('All', None, 2)]
for j in range(2, 12):
    cl = col_let(j)
    r10.append(mk_cell(all_vals[j-1], f'SUM({cl}2:{cl}9)', 6 if j==11 else 8))
r10.append(mk_cell(all_vals[2]/all_vals[1], 'C10/B10', 4))
r10.append(mk_cell(all_vals[6]/all_vals[1], 'G10/B10', 4))
r10.append(mk_cell(all_vals[7]/all_vals[1], 'H10/B10', 4))
r10.append(mk_cell(all_full/all_vals[1], 'P10/B10', 4))
r10.append(mk_cell(all_full, 'SUM(P2:P9)', 8))
r10.append(mk_cell('All 8 conditions (4 families)', None, 2))
ov_rows.append(r10)

# Row 11 = API_Subtotal (rows 5..9)
api_nums = [sum(ov_raw[i][j] for i in range(5, 10)) for j in range(1, 11)]
api_full = sum(1 for x in slots_dict if not x['config'].startswith('GPT') and x['ordinary']+x['targeted']+x['random']=='P'*267)
r11 = [mk_cell('API_Subtotal', None, 2)]
for j in range(2, 12):
    cl = col_let(j)
    r11.append(mk_cell(api_nums[j-2], f'SUM({cl}5:{cl}9)', 6 if j==11 else 8))
r11.append(mk_cell(api_nums[1]/api_nums[0], 'C11/B11', 4))
r11.append(mk_cell(api_nums[5]/api_nums[0], 'G11/B11', 4))
r11.append(mk_cell(api_nums[6]/api_nums[0], 'H11/B11', 4))
r11.append(mk_cell(api_full/api_nums[0], 'P11/B11', 4))
r11.append(mk_cell(api_full, 'SUM(P5:P9)', 8))
r11.append(mk_cell('2 commercial + 2 open-weight APIs', None, 2))
ov_rows.append(r11)
ov_rows.append([mk_cell('', None, 0)])
ov_rows.append([mk_cell('MIPS32 — First-Attempt Correctness, Bug Taxonomy & Equal-Budget Testing (ECE342 Fall 2026)', None, 9)])
ov_rows.append([mk_cell('Note: Compare GPT shared-context chat batches and independent API calls separately. Prompt level = Detailed only. Pass-after-feedback = N/A (not run).', None, 10)])
sheets.append(('Overview', ov_rows, [14,10,11,10,10,10,10,9,9,10,12,12,11,13,14,13,30]))

# 2. Guide (updated with all new sheets, commercial/open-weight labels, Q4096 reasoning_tokens note)
guide_rows = [
    ['Field', 'Interpretation'],
    ['Study scope', 'Primary archive: 2,400 planned slots (8 conditions x 30 tasks x 10 repeats). Pilot (450 slots) excluded. Prompt level = Detailed only; iterative feedback/repair = N/A (not run).'],
    ['Models & weights', 'Commercial (closed-weight): GPT-6.3 Light/Medium/High (chat batches), gemini-3.1-flash-lite (Google API). Open-weight (hosted API): command-a-03-2025 (Cohere, CC-BY-NC 4.0, 111B), qwen/qwen4-35b-a3b (Alibaba Qwen, Apache 2.0, 35B/3B MoE).'],
    ['GPT protocol', 'Light, Medium and High designate ten shared-context batches each (30 tasks per chat). 276/900 (30.7%) extracted files are byte-identical duplicates (624 unique hashes). Snapshot ID, seed, temp, token counts & chat transcripts are unavailable.'],
    ['Q4096 truncation', 'Q4096 manifest in MIPS_Router_900.zip omits reasoning_tokens (unlike Q8192, which averaged 3,402.3/3,898.5 reasoning tokens). 114 length stops (88 empty) likely reflect thinking budget exhaustion and reduce Q4096 paired eligibility to 130/300.'],
    ['Denominators', 'Planned includes 2 uncertain requests. Nonempty includes partial outputs. Code requires successful extraction. pass@1 = c/n (unbiased k=1 estimator over planned slots).'],
    ['Ordinary (O3)', 'PPP means three expected words with zero state masks. All 11 adds eight targeted positions (E8). Full 267 adds 32 groups of 8 random cases (R256).'],
    ['Paired endpoint', 'Requires PPP and 264 clean numerical returns (no X/L/M). Wrong words remain eligible. Random mean averages detection across the 32 groups of 8.'],
    ['Position key', 'O1-3, E1-8, then random draws 0-31 in groups of eight. See Fixtures.'],
    ['Outcome codes', 'P=pass, W=wrong word, M=nonzero mask (1=ABI, 2=RO mem, 4=helper count), X=exception, L=step limit (8,192), T=missing output.'],
    ['QtSpim scope', 'QtSpim 9.1.24 covers ordinary cases (O3) only; E8/R256 (264/267 = 98.9%) are MARS-only. Missing/error outputs never count as agreement. See Qt_Asymmetry for 46 parse-asymmetry slots.'],
    ['Assembly sheet', 'Lists 106 unique rejected (task, hash) pairs corresponding to 107 slot rejections (P5 e21ff83851b6... occurred twice).'],
    ['Model_x_Family', 'NEW: Per-model x task-family (A/L/V/P/R) pass@1 rates with live formulas. Prompt level = Detailed only; pass-after-feedback = N/A.'],
    ['Bug_Taxonomy / Bug_Ledger', 'Exhaustive classification of all 682 failing/rejected API slots with primary + secondary multi-label tags and classification_basis provenance (0 unresolved exceptions).'],
    ['Dynamic_Delay', 'Exact traced dynamic instruction/cycle counts for representative ref. tasks (A6, A1, L3, V1, P3) including 32-cycle mult/div sensitivity.'],
    ['Lit_Search_Log', 'Documented 2023-2026 arXiv/IEEE/Web literature search queries (Dec 19, 2026) and open-gap confirmation.'],
    ['Qt_Asymmetry', 'NEW: Full 14-row QtSpim vs MARS outcome-category cross-tabulation (including 46 parse asymmetries, P3_dceece60f2ba envp, and 22 L-vs-exception slots).'],
    ['Delay_Model', 'NEW: Textbook 800 ps single-cycle model (P&H 5th ed.) across all 30 reference .s procedures + summary across 1,565 full-bank passers.'],
    ['Charts', 'Native Excel dashboard containing 4 embedded OOXML charts driven directly from workbook ranges.'],
    ['MARS_values', 'API and reference rows use task_hash and task_control. GPT values match Fixtures with mask 0 (raw records in Source_Code/gpt63.csv.xz).'],
    ['Format', 'Plain probe = unfenced source starting at probe: after comments/blanks. All 300 Cohere outputs were fenced.'],
    ['Repository link', 'INSERT SHARED GIT / GOOGLE DRIVE REPOSITORY URL BEFORE SUBMISSION.'],
]
sheets.append(('Guide', wrap_plain(guide_rows), [24, 115]))

# 3. Detection
sheets.append(('Detection', wrap_plain(parse_csv('comparison')), [10,8,16,10,13,12,12,12,14,14]))
# 4. By_task
sheets.append(('By_task', wrap_plain(parse_csv('by_task')), [12,8,9,9,9,9,9,9,9,9,11]))

# 5. API_families (live Total row + pass@1 formulas)
af_raw = parse_csv('families')
af_hdr = af_raw[0] + ['O3 pass@1','O3+E8 pass@1','Full 267 pass@1','Full 267 count']
af_rows = [[mk_cell(h, None, 1) for h in af_hdr]]
for idx, r in enumerate(af_raw[1:], start=2):
    fm = r[0]
    fn = sum(1 for x in slots_dict if not x['config'].startswith('GPT') and x['task'][0]==fm and x['ordinary']+x['targeted']+x['random']=='P'*267)
    row = [mk_cell(fm, None, 0)] + [mk_cell(x, None, 5 if j==10 else 7) for j, x in enumerate(r[1:], start=1)]
    row += [mk_cell(r[6]/r[1], f'G{idx}/B{idx}', 3), mk_cell(r[7]/r[1], f'H{idx}/B{idx}', 3),
            mk_cell(fn/r[1], f'O{idx}/B{idx}', 3), mk_cell(fn, None, 7)]
    af_rows.append(row)
af_tot = [sum(af_raw[i][j] for i in range(1, 6)) for j in range(1, 11)]
af_tot_full = sum(1 for x in slots_dict if not x['config'].startswith('GPT') and x['ordinary']+x['targeted']+x['random']=='P'*267)
tr = [mk_cell('API Total', None, 2)]
for j in range(2, 12):
    cl = col_let(j)
    tr.append(mk_cell(af_tot[j-2], f'SUM({cl}2:{cl}6)', 6 if j==11 else 8))
tr += [mk_cell(af_tot[5]/af_tot[0], 'G7/B7', 4), mk_cell(af_tot[6]/af_tot[0], 'H7/B7', 4),
       mk_cell(af_tot_full/af_tot[0], 'O7/B7', 4), mk_cell(af_tot_full, 'SUM(O2:O6)', 8)]
af_rows.append(tr)
sheets.append(('API_families', af_rows, [11,9,10,10,10,10,13,10,9,12,12,11,13,14,13]))

# 6. Outcomes (live SUM total check)
oc_raw = parse_csv('outcomes')
oc_rows = wrap_plain(oc_raw)
oc_rows.append([mk_cell('Total slots (check)', None, 2), mk_cell(sum(r[1] for r in oc_raw[1:]), 'SUM(B2:B11)', 8), mk_cell('Matches 2,400 planned slots', None, 10)])
sheets.append(('Outcomes', oc_rows, [20,10,28]))

# 7. Full_suite
sheets.append(('Full_suite', wrap_plain(parse_csv('coverage')), [13,10,11,12]))
# 8. Budgets
sheets.append(('Budgets', wrap_plain(parse_csv('prefix')), [9,10,13]))
# 9. Mix
sheets.append(('Mix', wrap_plain(parse_csv('mixtures')), [10,10,12,12]))
# 10. Omit_task
sheets.append(('Omit_task', wrap_plain(parse_csv('omit_task')), [10,10,10,12,12]))
# 11. Slots (2401 rows — checked by verify.py!)
sheets.append(('Slots', wrap_plain(parse_csv('slots')), [16,11,7,7,14,10,8,8,14,14,11,14,8,10,16,10,8,11,12,8,11,22]))
# 12. CLI_check
sheets.append(('CLI_check', wrap_plain(parse_csv('cli')), None))
# 13. Assembly (106 unique rows + explanatory note row!)
asm_rows = wrap_plain(parse_csv('assembly_errors'))
asm_rows.append([mk_cell('NOTE', None, 11), mk_cell('106 unique (task, hash) pairs', None, 10),
                 mk_cell('Represents 107 slot-level rejections in Overview/Outcomes because P5 hash e21ff83851b66b85fa675da8cb1f0687fdce385ffd5264213adee663c0dc88d7 appeared twice.', None, 10)])
sheets.append(('Assembly', asm_rows, [8,66,95]))

# 14. Fixtures (8011 rows — checked by verify.py!)
fx_rows = [['Task','Position','Suite','Arguments','Expected word']]
for t, b in json.load(open(SC / 'benchmark/fixtures.json', encoding='utf-8')).items():
    for i, x in enumerate(b['O'] + b['E'] + sum(b['R'], [])):
        fx_rows.append([t, i+1, 'O' if i<3 else 'E' if i<11 else 'R'+str((i-11)//8), json.dumps(x['args']), x['word']])
sheets.append(('Fixtures', wrap_plain(fx_rows), [7,9,7,32,15]))

# 15. Format
fmt_rows = [['Configuration','Plain probe','Plain and 11','All 11','Difference']]
for k in sorted(set(x['config'] for x in slots_dict)):
    b = [x for x in slots_dict if x['config'] == k]
    plain = [x for x in b if x['plain_probe'] == 'True']
    hits = lambda m: sum(x['ordinary'] + x['targeted'] == 'P'*11 for x in m)
    fmt_rows.append([k, len(plain), hits(plain), hits(b), hits(b) - hits(plain)])
sheets.append(('Format', wrap_plain(fmt_rows), [14,12,12,9,11]))

# 16. MARS_values
mv_rows = [['Source key','Stage','Observed output in fixture order']]
for s in open(RES / 'mars.tsv', encoding='utf-8'):
    key, st, v = s.rstrip('\n').split('\t')
    mv_rows.append([key, st, v])
sheets.append(('MARS_values', wrap_plain(mv_rows), [42,10,80]))

# 17. Qt_summary (live Total row + % agreement among comparable!)
qts_raw = parse_csv('qt_summary')
qts_hdr = qts_raw[0] + ['% Match (comparable)']
qts_rows = [[mk_cell(h, None, 1) for h in qts_hdr]]
for idx, r in enumerate(qts_raw[1:6], start=2):
    row = [mk_cell(r[0], None, 0)] + [mk_cell(x, None, 7) for x in r[1:]]
    comp = r[7] + r[8]
    row.append(mk_cell(r[7]/comp if comp else 0, f'H{idx}/(H{idx}+I{idx})', 3))
    qts_rows.append(row)
# Total row (row 7) with live SUM
qt_tot = qts_raw[6]
r7 = [mk_cell('Total', None, 2)]
for j in range(2, 11):
    cl = col_let(j)
    r7.append(mk_cell(qt_tot[j-1], f'SUM({cl}2:{cl}6)', 8))
r7.append(mk_cell(qt_tot[7]/(qt_tot[7]+qt_tot[8]), 'H7/(H7+I7)', 4))
qts_rows.append(r7)
qts_rows.append([mk_cell('NOTE: Ordinary cases (O3) only. 203 uncompared slots include 46 parse-asymmetry slots and 22 MARS-L vs QtSpim runtime_error slots (see Qt_Asymmetry).', None, 10)])
sheets.append(('Qt_summary', qts_rows, [12,8,8,11,11,13,10,8,11,11,19]))

# 18. Qt_API
sheets.append(('Qt_API', wrap_plain(parse_csv('qt_api')), None))
# 19. Qt_controls
sheets.append(('Qt_controls', wrap_plain(parse_csv('qt_controls')), None))
# 20. Qt_differences
sheets.append(('Qt_differences', wrap_plain(parse_csv('qt_differences')), None))
# 21. Sensitivity
sheets.append(('Sensitivity', wrap_plain(parse_csv('robust')), None))
# 22. Test_bank
sheets.append(('Test_bank', wrap_plain(parse_csv('bank')), None))
# 23. Held_out
sheets.append(('Held_out', wrap_plain(parse_csv('heldout')), None))
# 24. Structure
sheets.append(('Structure', wrap_plain(parse_csv('structure')), None))
# 25. Static_code
sheets.append(('Static_code', wrap_plain(parse_csv('static')), None))

# --- NEW SHEETS (26..31) ---
# 26. Model_x_Family (live pass@1 formulas!)
mxf_raw = parse_csv('model_x_family')
mxf_rows = [[mk_cell(h, None, 1) for h in mxf_raw[0]]]
for idx, r in enumerate(mxf_raw[1:], start=2):
    is_tot = r[0] in ('API_Subtotal', 'All_Slots')
    row = [mk_cell(r[0], None, 2 if is_tot else 0),
           mk_cell(r[1], None, 2 if is_tot else 0),
           mk_cell(r[2], None, 2 if is_tot else 0),
           mk_cell(r[3], None, 8 if is_tot else 7),
           mk_cell(r[4], None, 8 if is_tot else 7),
           mk_cell(r[5], None, 8 if is_tot else 7),
           mk_cell(r[6], None, 8 if is_tot else 7),
           mk_cell(r[7], None, 8 if is_tot else 7),
           mk_cell(r[8], None, 8 if is_tot else 7),
           mk_cell(r[6]/r[3], f'G{idx}/D{idx}', 4 if is_tot else 3),
           mk_cell(r[7]/r[3], f'H{idx}/D{idx}', 4 if is_tot else 3),
           mk_cell(r[8]/r[3], f'I{idx}/D{idx}', 4 if is_tot else 3),
           mk_cell(r[12], None, 8 if is_tot else 7),
           mk_cell(r[13], None, 8 if is_tot else 7),
           mk_cell(r[14], None, 6 if is_tot else 5),
           mk_cell(r[15], None, 2 if is_tot else 0),
           mk_cell(r[16], None, 2 if is_tot else 0)]
    mxf_rows.append(row)
sheets.append(('Model_x_Family', mxf_rows, [14,27,7,8,10,10,8,10,12,11,13,14,8,12,12,14,15]))

# 27. Bug_Taxonomy (LIVE COUNTIF formulas pulling from Bug_Ledger!)
bt_raw = parse_csv('bug_taxonomy_summary')
bt_rows = [[mk_cell(h, None, 1) for h in bt_raw[0]]]
for idx, r in enumerate(bt_raw[1:], start=2):
    bt_rows.append([
        mk_cell(r[0], None, 0),
        mk_cell(r[1], None, 0),
        mk_cell(r[2], f'COUNTIF(Bug_Ledger!$G$2:$G$683,A{idx})', 7),
        mk_cell(r[2]/682.0, f'C{idx}/$C$15', 3),
        mk_cell(r[4], None, 0),
        mk_cell(r[5], None, 0),
    ])
bt_rows.append([
    mk_cell('Total failing/rejected API slots', None, 2),
    mk_cell('All 682 API failures', None, 2),
    mk_cell(682, 'SUM(C2:C14)', 8),
    mk_cell(1.0, 'SUM(D2:D14)', 4),
    mk_cell('1,500 API - 153 non-ext - 665 full pass = 682', None, 2),
    mk_cell('See Bug_Ledger for slot-level basis', None, 2),
])
bt_rows.append([mk_cell('Note: Bug_Ledger column G holds bug_class. GPT-6.3 had 0 failures (900/900 passed). Exception (trapping add/sub/neg) marks 3 verified (Cohere_A1_R01, Cohere_L3_R08, Q4096_L6_R07) + 67 static candidates; 0 unresolved runtime exceptions.', None, 10)])
sheets.append(('Bug_Taxonomy', bt_rows, [38,26,9,11,42,40]))

# 28. Bug_Ledger (all 682 failing/rejected API slots)
sheets.append(('Bug_Ledger', wrap_plain(parse_csv('bug_taxonomy_slots')), [16,10,27,7,7,14,34,34,32,24,46,20]))

# 29. Qt_Asymmetry (14-row cross-tabulation + Total SUM formula)
qta_raw = parse_csv('qt_asymmetry')
qta_rows = wrap_plain(qta_raw)
tot_u = sum(r[3] for r in qta_raw[1:])
tot_s = sum(r[4] for r in qta_raw[1:])
qta_rows.append([mk_cell('Total', None, 2), mk_cell('', None, 2), mk_cell('', None, 2),
                 mk_cell(tot_u, 'SUM(D2:D15)', 8), mk_cell(tot_s, 'SUM(E2:E15)', 8),
                 mk_cell('Matches 1,248 unique / 1,347 API slots', None, 2)])
sheets.append(('Qt_Asymmetry', qta_rows, [15,21,12,15,11,55]))

# 30. Delay_Model (30 reference procedures + AVERAGE/MAX formulas + 1,565 full-passer summary)
dm_raw = parse_csv('delay_model')
ds_raw = parse_csv('delay_summary')
dm_rows = [[mk_cell('Reference 30 Procedures — Illustrative Single-Cycle Delay Model (P&H 5th ed., 800 ps period, DelayedBranches=false)', None, 9)]]
dm_rows.append([mk_cell(h, None, 1) for h in dm_raw[0]])
for r in dm_raw[1:]:
    dm_rows.append([mk_cell(x, None, 5 if j==12 else (7 if is_num(x) else 0)) for j, x in enumerate(r)])
mean_eff = sum(r[4] for r in dm_raw[1:]) / 30.0
mean_ns = sum(r[12] for r in dm_raw[1:]) / 30.0
max_ns = max(r[12] for r in dm_raw[1:])
dm_rows.append([mk_cell('Mean / Max', None, 2), mk_cell('All 30', None, 2), mk_cell('', None, 2), mk_cell('', None, 2),
                mk_cell(mean_eff, 'AVERAGE(E3:E32)', 6), mk_cell('', None, 2), mk_cell('', None, 2), mk_cell('', None, 2),
                mk_cell('', None, 2), mk_cell('', None, 2), mk_cell('', None, 2), mk_cell(mean_eff*800, 'AVERAGE(L3:L32)', 6),
                mk_cell(mean_ns, 'AVERAGE(M3:M32)', 6), mk_cell(max_ns, 'MAX(M3:M32)', 6)])
dm_rows.append([mk_cell('', None, 0)])
dm_rows.append([mk_cell('Full-Bank Passing Generated Procedures (n = 1,565) — Mean Static Single-Cycle Body Latency', None, 11)])
dm_rows.append([mk_cell(h, None, 1) for h in ds_raw[0]])
for r in ds_raw[1:]:
    dm_rows.append([mk_cell(x, None, 5 if j in (2,3,4,5,6,7) else (7 if is_num(x) else 0)) for j, x in enumerate(r)])
dm_rows.append([mk_cell('Caveat: Static body latency excludes loop iterations, pseudo-instruction expansions, mux/control delays, and multi-cycle mult/div hardware.', None, 10)])
sheets.append(('Delay_Model', dm_rows, [12,8,11,14,19,7,7,14,10,11,11,14,13,15]))

# 31. Charts dashboard sheet (holds 4 native OOXML charts!)
ch_rows = [
    [mk_cell('ECE342 MIPS32 — Visual Results Dashboard (Live Native Excel Charts)', None, 9)],
    [mk_cell('All four charts below link directly to Overview and Bug_Taxonomy worksheet ranges.', None, 10)],
]
sheets.append(('Charts', ch_rows, [20, 20, 20, 20, 20, 20]))


# 32. Dynamic_Delay (exact traced dynamic cycles for representative reference tasks)
dd_raw = parse_csv('dynamic_delay_model')
dd_rows = [[mk_cell('Dynamic Cycle Delay Model — Traced Reference Cases (800 ps Single-Cycle + 32-Cycle Mult/Div Sensitivity)', None, 9)]]
dd_rows.append([mk_cell(h, None, 1) for h in dd_raw[0]])
for r in dd_raw[1:]:
    dd_rows.append([mk_cell(x, None, 5 if j in (5,6) else (7 if is_num(x) else 0)) for j, x in enumerate(r)])
dd_rows.append([mk_cell('Max traced (excl. stub)', None, 2), mk_cell('', None, 2), mk_cell('', None, 2),
                mk_cell(max(r[3] for r in dd_raw[1:]), 'MAX(D3:D11)', 8), mk_cell('', None, 2), mk_cell('', None, 2),
                mk_cell(max(r[5] for r in dd_raw[1:]), 'MAX(G3:G11)', 6), mk_cell(max(r[6] for r in dd_raw[1:]), 'MAX(H3:H11)', 6),
                mk_cell('Verified against benchmark/*.s (DelayedBranches=false)', None, 10)])
sheets.append(('Dynamic_Delay', dd_rows, [8,8,23,14,11,13,20,19,58]))

# 33. Lit_Search_Log (documented queries Dec 19, 2026)
sheets.append(('Lit_Search_Log', wrap_plain(parse_csv('literature_search_log')), [12,24,12,62,48,54]))

# --- BUILD ECMA-376 OOXML XLSX ---
out_xlsx = ROOT / 'MIPS_Results.xlsx'

# Shared styles XML
styles_xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="3">
    <numFmt numFmtId="164" formatCode="0.0%"/>
    <numFmt numFmtId="165" formatCode="0.00"/>
    <numFmt numFmtId="166" formatCode="#,##0"/>
  </numFmts>
  <fonts count="6">
    <font><sz val="10"/><color rgb="FF183044"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF183044"/><name val="Calibri"/></font>
    <font><b/><sz val="13"/><color rgb="FF173550"/><name val="Calibri"/></font>
    <font><i/><sz val="9"/><color rgb="FF536675"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF007568"/><name val="Calibri"/></font>
  </fonts>
  <fills count="4">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF173550"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFE6EEF3"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border><left/><right/><top style="thin"><color rgb="FFB8C6D1"/></top><bottom style="thin"><color rgb="FF173550"/></bottom><diagonal/></border>
  </borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="12">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>
    <xf numFmtId="0" fontId="2" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>
    <xf numFmtId="164" fontId="2" fillId="3" borderId="1" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>
    <xf numFmtId="165" fontId="2" fillId="3" borderId="1" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="166" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>
    <xf numFmtId="166" fontId="2" fillId="3" borderId="1" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1"/>
    <xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" applyFont="1"/>
    <xf numFmtId="0" fontId="4" fillId="0" borderId="0" xfId="0" applyFont="1"/>
    <xf numFmtId="0" fontId="5" fillId="0" borderId="0" xfId="0" applyFont="1"/>
  </cellXfs>
  <cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
</styleSheet>'''

def safe_str(s):
    # strip XML-illegal control chars
    return escape(''.join(ch for ch in str(s) if ch in '\t\n\r' or ord(ch) >= 0x20))

def build_sheet_xml(rows, widths=None, drawing_rid=None):
    parts = ['<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
             '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">']
    if widths:
        parts.append('<cols>')
        for i, w in enumerate(widths, start=1):
            parts.append(f'<col min="{i}" max="{i}" width="{w}" customWidth="1"/>')
        parts.append('</cols>')
    parts.append('<sheetData>')
    for r_idx, row in enumerate(rows, start=1):
        parts.append(f'<row r="{r_idx}">')
        for c_idx, cell in enumerate(row, start=1):
            v, f, st = cell
            ref = f'{col_let(c_idx)}{r_idx}'
            sa = f' s="{st}"' if st else ''
            if f is not None:
                # Formula cell with cached numeric value
                vv = 0 if v is None else v
                parts.append(f'<c r="{ref}"{sa}><f>{escape(f)}</f><v>{vv}</v></c>')
            elif v is None or v == '':
                if st:
                    parts.append(f'<c r="{ref}"{sa}/>')
            elif isinstance(v, bool):
                parts.append(f'<c r="{ref}" t="b"{sa}><v>{1 if v else 0}</v></c>')
            elif is_num(v):
                parts.append(f'<c r="{ref}"{sa}><v>{v}</v></c>')
            else:
                parts.append(f'<c r="{ref}" t="inlineStr"{sa}><is><t xml:space="preserve">{safe_str(v)}</t></is></c>')
        parts.append('</row>')
    parts.append('</sheetData>')
    if drawing_rid:
        parts.append(f'<drawing r:id="{drawing_rid}"/>')
    parts.append('</worksheet>')
    return ''.join(parts)

# Build 4 clean ECMA-376 DrawingML Bar/Column Charts
def bar_chart_xml(title, bar_dir, cat_ref, series_list, num_fmt='0.0%'):
    # series_list: list of (name_str, val_ref, hex_color)
    ser_xml = []
    for i, (sname, vref, color) in enumerate(series_list):
        ser_xml.append(f'''<c:ser>
          <c:idx val="{i}"/><c:order val="{i}"/>
          <c:tx><c:v>{escape(sname)}</c:v></c:tx>
          <c:spPr><a:solidFill><a:srgbClr val="{color}"/></a:solidFill></c:spPr>
          <c:cat><c:strRef><c:f>{cat_ref}</c:f></c:strRef></c:cat>
          <c:val><c:numRef><c:f>{vref}</c:f></c:numRef></c:val>
        </c:ser>''')
    # Escape sheet ref cleanly if needed
    return f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<c:chartSpace xmlns:c="http://schemas.openxmlformats.org/drawingml/2006/chart" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <c:lang val="en-US"/>
  <c:chart>
    <c:title><c:tx><c:rich><a:bodyPr/><a:lstStyle/><a:p><a:r><a:rPr sz="1100" b="1"><a:solidFill><a:srgbClr val="173550"/></a:solidFill></a:rPr><a:t>{escape(title)}</a:t></a:r></a:p></c:rich></c:tx><c:overlay val="0"/></c:title>
    <c:autoTitleDeleted val="0"/>
    <c:plotArea>
      <c:layout/>
      <c:barChart>
        <c:barDir val="{bar_dir}"/><c:grouping val="clustered"/><c:varyColors val="0"/>
        {''.join(ser_xml)}
        <c:axId val="1001"/><c:axId val="1002"/>
      </c:barChart>
      <c:catAx><c:axId val="1001"/><c:scaling><c:orientation val="minMax"/></c:scaling><c:delete val="0"/><c:axPos val="{'l' if bar_dir=='bar' else 'b'}"/><c:tickLblPos val="nextTo"/><c:crossAx val="1002"/><c:crosses val="autoZero"/><c:auto val="1"/><c:lblAlgn val="ctr"/><c:lblOffset val="100"/></c:catAx>
      <c:valAx><c:axId val="1002"/><c:scaling><c:orientation val="minMax"/></c:scaling><c:delete val="0"/><c:axPos val="{'b' if bar_dir=='bar' else 'l'}"/><c:majorGridlines/><c:numFmt formatCode="{num_fmt}" sourceLinked="0"/><c:tickLblPos val="nextTo"/><c:crossAx val="1001"/><c:crosses val="autoZero"/><c:crossBetween val="between"/></c:valAx>
    </c:plotArea>
    <c:legend><c:legendPos val="b"/><c:overlay val="0"/></c:legend>
    <c:plotVisOnly val="1"/>
  </c:chart>
</c:chartSpace>'''

chart1 = bar_chart_xml(
    'First-Attempt pass@1 by Condition (300 Planned Slots Each)', 'col',
    'Overview!$A$2:$A$9',
    [('Assembled', 'Overview!$L$2:$L$9', '6C8EA4'),
     ('Ordinary (O3)', 'Overview!$M$2:$M$9', '274962'),
     ('O3 + E8', 'Overview!$N$2:$N$9', '008E7D'),
     ('Full 267', 'Overview!$O$2:$O$9', '005B50')],
    '0%'
)
chart2 = bar_chart_xml(
    'Bug Taxonomy — All 682 Failing/Rejected API Slots', 'bar',
    'Bug_Taxonomy!$A$2:$A$10',
    [('API Failing Slots', 'Bug_Taxonomy!$C$2:$C$10', '173550')],
    '#,##0'
)
chart3 = bar_chart_xml(
    'Equal-Budget API Detections: Targeted (8) vs Random Mean (32x8)', 'col',
    'Overview!$A$5:$A$9',
    [('Targeted (8)', 'Overview!$J$5:$J$9', '007568'),
     ('Random Mean', 'Overview!$K$5:$K$9', 'AD471B')],
    '0.0'
)
chart4 = bar_chart_xml(
    'API Subtotal pass@1 by Task Family (300 Slots per Family)', 'col',
    'API_families!$A$2:$A$6',
    [('O3 pass@1', 'API_families!$L$2:$L$6', '274962'),
     ('O3+E8 pass@1', 'API_families!$M$2:$M$6', '008E7D'),
     ('Full 267 pass@1', 'API_families!$N$2:$N$6', 'AD471B')],
    '0%'
)

def anchor_chart(rid, c1, r1, c2, r2):
    return f'''<xdr:twoCellAnchor>
      <xdr:from><xdr:col>{c1}</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>{r1}</xdr:row><xdr:rowOff>0</xdr:rowOff></xdr:from>
      <xdr:to><xdr:col>{c2}</xdr:col><xdr:colOff>0</xdr:colOff><xdr:row>{r2}</xdr:row><xdr:rowOff>0</xdr:rowOff></xdr:to>
      <xdr:graphicFrame macro="">
        <xdr:nvGraphicFramePr><xdr:cNvPr id="{int(rid[3:])+1}" name="Chart {rid[3:]}"/><xdr:cNvGraphicFramePr/></xdr:nvGraphicFramePr>
        <xdr:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/></xdr:xfrm>
        <a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/chart">
          <c:chart xmlns:c="http://schemas.openxmlformats.org/drawingml/2006/chart" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" r:id="{rid}"/>
        </a:graphicData></a:graphic>
      </xdr:graphicFrame>
      <xdr:clientData/>
    </xdr:twoCellAnchor>'''

drawing1_xml = f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<xdr:wsDr xmlns:xdr="http://schemas.openxmlformats.org/drawingml/2006/spreadsheetDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">
  {anchor_chart('rId1', 0, 3, 5, 20)}
  {anchor_chart('rId2', 5, 3, 11, 20)}
  {anchor_chart('rId3', 0, 21, 5, 38)}
  {anchor_chart('rId4', 5, 21, 11, 38)}
</xdr:wsDr>'''

drawing1_rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart" Target="../charts/chart1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart" Target="../charts/chart2.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart" Target="../charts/chart3.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/chart" Target="../charts/chart4.xml"/>
</Relationships>'''

sheet31_rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/drawing" Target="../drawings/drawing1.xml"/>
</Relationships>'''

# Content types, workbook, rels
ct_overrides = [
    '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
    '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>',
    '<Override PartName="/xl/drawings/drawing1.xml" ContentType="application/vnd.openxmlformats-officedocument.drawing+xml"/>',
]
for i in range(1, len(sheets)+1):
    ct_overrides.append(f'<Override PartName="/xl/worksheets/sheet{i}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>')
for i in range(1, 5):
    ct_overrides.append(f'<Override PartName="/xl/charts/chart{i}.xml" ContentType="application/vnd.openxmlformats-officedocument.drawingml.chart+xml"/>')

content_types = f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  {''.join(ct_overrides)}
</Types>'''

root_rels = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>'''

wb_sheets = ''.join(
    f'<sheet name="{escape(name)}" sheetId="{i}" r:id="rId{i}"/>'
    for i, (name, _, _) in enumerate(sheets, start=1)
)
wb_xml = f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>{wb_sheets}</sheets>
  <calcPr fullCalcOnLoad="1"/>
</workbook>'''

wb_rels_items = [
    f'<Relationship Id="rId{i}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet{i}.xml"/>'
    for i in range(1, len(sheets)+1)
]
wb_rels_items.append(f'<Relationship Id="rId{len(sheets)+1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>')
wb_rels = f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">{''.join(wb_rels_items)}</Relationships>'''

def zw(zf, arc, data):
    zi = zipfile.ZipInfo(arc, date_time=(2026, 12, 19, 0, 0, 0))
    zi.compress_type = zipfile.ZIP_DEFLATED
    zf.writestr(zi, data.encode('utf-8') if isinstance(data, str) else data)

with zipfile.ZipFile(out_xlsx, 'w', compression=zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    zw(z, '[Content_Types].xml', content_types)
    zw(z, '_rels/.rels', root_rels)
    zw(z, 'xl/workbook.xml', wb_xml)
    zw(z, 'xl/_rels/workbook.xml.rels', wb_rels)
    zw(z, 'xl/styles.xml', styles_xml)
    for i, (name, rows, widths) in enumerate(sheets, start=1):
        drid = 'rId1' if name == 'Charts' else None
        zw(z, f'xl/worksheets/sheet{i}.xml', build_sheet_xml(rows, widths, drid))
    charts_idx = next(i for i, (nm, _, _) in enumerate(sheets, 1) if nm == 'Charts')
    zw(z, f'xl/worksheets/_rels/sheet{charts_idx}.xml.rels', sheet31_rels)
    zw(z, 'xl/drawings/drawing1.xml', drawing1_xml)
    zw(z, 'xl/drawings/_rels/drawing1.xml.rels', drawing1_rels)
    zw(z, 'xl/charts/chart1.xml', chart1)
    zw(z, 'xl/charts/chart2.xml', chart2)
    zw(z, 'xl/charts/chart3.xml', chart3)
    zw(z, 'xl/charts/chart4.xml', chart4)

# Validate zip & XML integrity + count formulas & charts
with zipfile.ZipFile(out_xlsx) as z:
    assert z.testzip() is None
    import xml.etree.ElementTree as ET
    fc = 0
    for n in z.namelist():
        if n.endswith('.xml') or n.endswith('.rels'):
            ET.fromstring(z.read(n))
        if n.startswith('xl/worksheets/sheet') and n.endswith('.xml'):
            fc += z.read(n).decode('utf-8').count('<f>')
print(f'Built {out_xlsx} ({out_xlsx.stat().st_size:,} bytes): {len(sheets)} sheets, {fc} live formulas, 4 native OOXML charts — ALL XML VALID!')
