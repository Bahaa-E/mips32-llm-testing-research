"""Build auditable, formula-driven final MIPS_Results.xlsx workbook (9 primary + 4 raw audit sheets)."""
import csv
from collections import defaultdict
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
RES = HERE / 'results'
EV = REPO / 'Evidence'
OUT = REPO / 'MIPS_Results.xlsx'


def read_csv(p):
    with open(p, encoding='utf-8') as f:
        return list(csv.DictReader(f))


# Styles
NAVY = '1F3A5F'
SLATE = 'E9EEF5'
SUBTOTAL = 'D9E2EC'
WHITE = 'FFFFFF'
BORDER_COL = 'B0BEC5'
thin = Side(style='thin', color=BORDER_COL)
med_top = Side(style='medium', color=NAVY)
BDR = Border(left=thin, right=thin, top=thin, bottom=thin)
BDR_HDR = Border(left=thin, right=thin, top=med_top, bottom=med_top)
F_HDR = Font(name='Calibri', size=10, bold=True, color=WHITE)
F_TITLE = Font(name='Calibri', size=13, bold=True, color=NAVY)
F_SUB = Font(name='Calibri', size=9, italic=True, color='555555')
F_SEC = Font(name='Calibri', size=10, bold=True, color=NAVY)
F_BODY = Font(name='Calibri', size=9.5, color='111111')
F_BOLD = Font(name='Calibri', size=9.5, bold=True, color='111111')
FILL_HDR = PatternFill('solid', fgColor=NAVY)
FILL_ZEBRA = PatternFill('solid', fgColor='F6F8FA')
FILL_SUB = PatternFill('solid', fgColor=SUBTOTAL)
AL_L = Alignment(horizontal='left', vertical='center', wrap_text=False)
AL_R = Alignment(horizontal='right', vertical='center')
AL_C = Alignment(horizontal='center', vertical='center')


def style_header(ws, row, ncols):
    for c in range(1, ncols + 1):
        cell = ws.cell(row=row, column=c)
        cell.font = F_HDR
        cell.fill = FILL_HDR
        cell.alignment = AL_C
        cell.border = BDR_HDR
    ws.row_dimensions[row].height = 20


def style_row(ws, row, ncols, fill=None, bold=False, align_map=None):
    for c in range(1, ncols + 1):
        cell = ws.cell(row=row, column=c)
        cell.font = F_BOLD if bold else F_BODY
        if fill:
            cell.fill = fill
        cell.border = BDR
        if align_map and c in align_map:
            cell.alignment = align_map[c]
        else:
            cell.alignment = AL_L if c == 1 else AL_R


def autofit(ws, max_w=48, min_w=9):
    for col_idx in range(1, ws.max_column + 1):
        col = get_column_letter(col_idx)
        mx = 0
        for row_idx in range(1, min(ws.max_row + 1, 200)):
            v = ws.cell(row=row_idx, column=col_idx).value
            if v is None:
                continue
            s = str(v)
            mx = max(mx, 12 if s.startswith('=') else len(s))
        ws.column_dimensions[col].width = max(min_w, min(max_w, mx + 2.5))


def add_title(ws, title, subtitle):
    ws.cell(1, 1, title).font = F_TITLE
    ws.cell(2, 1, subtitle).font = F_SUB
    ws.row_dimensions[1].height = 22
    ws.row_dimensions[2].height = 16


def main():
    wb = Workbook()
    wb.remove(wb.active)

    ws_sum = wb.create_sheet('Summary')
    ws_mxf = wb.create_sheet('Model_x_Family')
    ws_fun = wb.create_sheet('Funnel')
    ws_eqb = wb.create_sheet('Equal_Budget')
    ws_sen = wb.create_sheet('Sensitivity')
    ws_qt  = wb.create_sheet('QtSpim_vs_MARS')
    ws_tax = wb.create_sheet('Bug_Taxonomy')
    ws_dly = wb.create_sheet('Delay_Model')
    ws_rep = wb.create_sheet('Reproducibility')
    ws_sl  = wb.create_sheet('Slots_2400')
    ws_bl  = wb.create_sheet('Bug_Ledger_682')
    ws_bt  = wb.create_sheet('By_Task_30')
    ws_lit = wb.create_sheet('Lit_Search_Log')

    slots = read_csv(RES / 'slots.csv')
    summary_csv = {r['config']: r for r in read_csv(RES / 'summary.csv')}
    mxf_rows = read_csv(RES / 'model_x_family.csv')
    comp_rows = {r['group']: r for r in read_csv(RES / 'comparison.csv')}
    fam_rows = read_csv(RES / 'families.csv')
    pref_rows = read_csv(RES / 'prefix.csv')
    rob_rows = read_csv(RES / 'robust.csv')
    qt_sum_rows = read_csv(RES / 'qt_summary.csv')
    qt_asym_rows = read_csv(RES / 'qt_asymmetry.csv')
    qt_diff_rows = read_csv(RES / 'qt_differences.csv')
    tax_sum_rows = read_csv(RES / 'bug_taxonomy_summary.csv')
    tax_ledger = read_csv(EV / 'Bug_Taxonomy.csv')
    dm_rows = read_csv(RES / 'delay_model.csv')
    ds_rows = read_csv(RES / 'delay_summary.csv')
    dyn_rows = read_csv(RES / 'dynamic_delay_model.csv')
    by_task_rows = read_csv(RES / 'by_task.csv')
    lit_rows = read_csv(RES / 'literature_search_log.csv')
    held_rows = read_csv(RES / 'heldout.csv')

    configs = ['GPT_Light', 'GPT_Medium', 'GPT_High', 'Gemini', 'Cohere', 'Q4096', 'Q8192', 'Qoff']
    api_cfgs = ['Gemini', 'Cohere', 'Q4096', 'Q8192', 'Qoff']

    # 1. FUNNEL
    add_title(ws_fun, 'Evaluation Attrition Funnel (All 8 Conditions)',
              'Source: Source_Code/results/slots.csv (2,400 planned slots; 300 per condition). Subtotals use live Excel SUM formulas.')
    fun_hdr = ['Condition', 'Track', 'Planned', 'Available', 'Nonempty', 'Code Ext.', 'Assembled',
               'O3 Pass', 'O3+E8 Pass', 'Paired (771 API)', 'All 267 Pass', 'O3 pass@1', 'O3+E8 pass@1', 'Full pass@1']
    for c, h in enumerate(fun_hdr, 1):
        ws_fun.cell(4, c, h)
    style_header(ws_fun, 4, len(fun_hdr))

    r = 5
    for cfg in configs:
        sub = [s for s in slots if s['config'] == cfg]
        track = 'Chat UI' if cfg.startswith('GPT') else 'API'
        vals = [
            cfg, track, len(sub),
            sum(1 for s in sub if s['status'] != 'uncertain'),
            sum(1 for s in sub if s['bytes'] and int(s['bytes']) > 0),
            sum(1 for s in sub if s['code_sha256']),
            sum(1 for s in sub if s['MARS'] == 'assembled'),
            sum(1 for s in sub if s['ordinary'] == 'PPP'),
            sum(1 for s in sub if s['ordinary'] + s['targeted'] == 'P' * 11),
            sum(1 for s in sub if s['ordinary'] == 'PPP' and len(s['random']) == 256 and set(s['targeted'] + s['random']) <= set('PW')),
            sum(1 for s in sub if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267),
            f'=H{r}/C{r}', f'=I{r}/C{r}', f'=K{r}/C{r}',
        ]
        for c, v in enumerate(vals, 1):
            ws_fun.cell(r, c, v)
        style_row(ws_fun, r, len(fun_hdr), fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_L, 2: AL_C})
        for c in [12, 13, 14]:
            ws_fun.cell(r, c).number_format = '0.0%'
        r += 1

    for lbl, r1, r2 in [('Chat Subtotal', 5, 7), ('API Subtotal', 8, 12), ('All Slots', 5, 12)]:
        ws_fun.cell(r, 1, lbl)
        ws_fun.cell(r, 2, 'Chat' if 'Chat' in lbl else ('API' if 'API' in lbl else 'Combined'))
        for c in range(3, 12):
            col = get_column_letter(c)
            ws_fun.cell(r, c, f'=SUM({col}{r1}:{col}{r2})')
        ws_fun.cell(r, 12, f'=H{r}/C{r}').number_format = '0.0%'
        ws_fun.cell(r, 13, f'=I{r}/C{r}').number_format = '0.0%'
        ws_fun.cell(r, 14, f'=K{r}/C{r}').number_format = '0.0%'
        style_row(ws_fun, r, len(fun_hdr), fill=FILL_SUB, bold=True, align_map={1: AL_L, 2: AL_C})
        r += 1

    ws_fun.cell(r + 1, 1, 'O3-to-E8 API Losses (Reconciled from Slots_2400):').font = F_SEC
    o3_api = [s for s in slots if not s['config'].startswith('GPT') and s['ordinary'] == 'PPP']
    e8_losses = [s for s in o3_api if s['targeted'] != 'PPPPPPPP']
    loss_w = sum(1 for s in e8_losses if set(s['targeted']) <= set('PW'))
    loss_x = sum(1 for s in e8_losses if 'X' in s['targeted'])
    loss_l = sum(1 for s in e8_losses if 'X' not in s['targeted'] and 'L' in s['targeted'])
    for idx, (k, v) in enumerate([
        ('Total O3->E8 losses', '=H14-I14'),
        ('  Wrong word only (PW)', loss_w),
        ('  Exception (X)', loss_x),
        ('  Step limit (L)', loss_l),
        ('R256-only failures (E8 pass, R256 fail)', '=I14-K14'),
        ('Check sum (Wrong+Exc+Limit - O3->E8)', f'=B{r+3}+B{r+4}+B{r+5}-B{r+2}'),
    ]):
        ws_fun.cell(r + 2 + idx, 1, k).font = F_BOLD if idx in (0, 4, 5) else F_BODY
        ws_fun.cell(r + 2 + idx, 2, v).font = F_BOLD if idx in (0, 4, 5) else F_BODY
    ws_fun.freeze_panes = 'C5'
    autofit(ws_fun)

    # 2. MODEL_X_FAMILY
    add_title(ws_mxf, 'Pass@1 by Model Condition x Task Family (and Post-Hoc Derived Difficulty Tiers)',
              'Source: Source_Code/results/model_x_family.csv & slots.csv. Prompt level = Detailed only; pass-after-feedback = N/A (not run).')
    mxf_hdr = ['Condition', 'Weights / License', 'Family', 'Planned', 'Extracted', 'Assembled', 'O3 Pass',
               'O3+E8 Pass', 'Full 267 Pass', 'O3 pass@1', 'O3+E8 pass@1', 'Full pass@1', 'Paired',
               'E8 Wrong', 'R256 Mean', 'Prompt Level', 'Feedback']
    for c, h in enumerate(mxf_hdr, 1):
        ws_mxf.cell(4, c, h)
    style_header(ws_mxf, 4, len(mxf_hdr))
    r = 5
    for x in mxf_rows:
        is_sub = x['config'] in ('API_Subtotal', 'All_Slots')
        vals = [
            x['config'], x['weight_access'], x['family'],
            int(x['planned']), int(x['extracted']), int(x['assembled']),
            int(x['o3_pass']), int(x['o3_e8_pass']), int(x['full267_pass']),
            f'=G{r}/D{r}', f'=H{r}/D{r}', f'=I{r}/D{r}',
            int(x['paired']), int(x['target_wrong']), float(x['random_mean']),
            x['prompt_level'], x['pass_after_feedback'],
        ]
        for c, v in enumerate(vals, 1):
            ws_mxf.cell(r, c, v)
        style_row(ws_mxf, r, len(mxf_hdr), fill=FILL_SUB if is_sub else (FILL_ZEBRA if r % 2 == 0 else None),
                  bold=is_sub, align_map={1: AL_L, 2: AL_L, 3: AL_C, 16: AL_C, 17: AL_C})
        for c in [10, 11, 12]:
            ws_mxf.cell(r, c).number_format = '0.0%'
        ws_mxf.cell(r, 15).number_format = '0.00'
        r += 1

    r += 1
    ws_mxf.cell(r, 1, 'Post-Hoc Derived Difficulty Tiers (Empirical API Full-Bank pass@1 Tertiles -- NOT Pre-Registered)').font = F_SEC
    r += 1
    dm_map = {x['task']: int(x['effective_static_instr']) for x in dm_rows}
    task_full = defaultdict(int)
    for s in slots:
        if s['config'] in api_cfgs and s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267:
            task_full[s['task']] += 1
    ranked = sorted(dm_map.keys(), key=lambda t: (-task_full[t] / 50.0, dm_map[t], t))
    tier_map = {t: ('Easy' if i < 10 else ('Medium' if i < 20 else 'Hard')) for i, t in enumerate(ranked)}
    t_hdr = ['Derived Tier', 'Tasks (10 each)', 'Mean Ref Instr.', 'GPT L/M/H', 'Gemini', 'Cohere', 'Q4096', 'Q8192', 'Qoff', 'API Full Pass', 'API Planned', 'API pass@1']
    for c, h in enumerate(t_hdr, 1):
        ws_mxf.cell(r, c, h)
    style_header(ws_mxf, r, len(t_hdr))
    r += 1
    for tier in ['Easy', 'Medium', 'Hard']:
        ts = sorted(t for t, tr in tier_map.items() if tr == tier)
        mean_ref = sum(dm_map[t] for t in ts) / len(ts)
        def fp(cfg_list):
            return sum(1 for s in slots if s['config'] in cfg_list and s['task'] in ts and s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267)
        api_fl = fp(api_cfgs)
        row_vals = [tier, ', '.join(ts), mean_ref,
                    fp(['GPT_Light']) / 100.0, fp(['Gemini']) / 100.0, fp(['Cohere']) / 100.0,
                    fp(['Q4096']) / 100.0, fp(['Q8192']) / 100.0, fp(['Qoff']) / 100.0,
                    api_fl, 500, f'=J{r}/K{r}']
        for c, v in enumerate(row_vals, 1):
            ws_mxf.cell(r, c, v)
        style_row(ws_mxf, r, len(t_hdr), fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_L, 2: AL_L})
        ws_mxf.cell(r, 3).number_format = '0.0'
        for c in [4, 5, 6, 7, 8, 9, 12]:
            ws_mxf.cell(r, c).number_format = '0.0%'
        r += 1
    ws_mxf.freeze_panes = 'D5'
    autofit(ws_mxf, max_w=42)

    # 3. EQUAL_BUDGET
    add_title(ws_eqb, 'Equal-Budget Wrong-Word Detection (8 Targeted vs. 32x8 Random)',
              'Source: Source_Code/results/comparison.csv, families.csv, prefix.csv, heldout.csv. All totals & gaps use live formulas.')
    for c, h in enumerate(['API Condition', 'Eligible (n)', 'Targeted (E8)', 'Random Mean', 'E8 %', 'R256 %', 'Gap (pp)'], 1):
        ws_eqb.cell(4, c, h)
    style_header(ws_eqb, 4, 7)
    r = 5
    for cfg in api_cfgs:
        sc = summary_csv[cfg]
        vals = [cfg, int(sc['paired']), int(sc['target_wrong']), float(sc['random_mean']), f'=C{r}/B{r}', f'=D{r}/B{r}', f'=(E{r}-F{r})*100']
        for c, v in enumerate(vals, 1):
            ws_eqb.cell(r, c, v)
        style_row(ws_eqb, r, 7, fill=FILL_ZEBRA if r % 2 == 0 else None)
        ws_eqb.cell(r, 4).number_format = '0.00'
        ws_eqb.cell(r, 5).number_format = '0.00%'
        ws_eqb.cell(r, 6).number_format = '0.00%'
        ws_eqb.cell(r, 7).number_format = '+0.00;-0.00;0.00'
        r += 1
    for c, v in enumerate(['API Total', '=SUM(B5:B9)', '=SUM(C5:C9)', '=SUM(D5:D9)', '=C10/B10', '=D10/B10', '=(E10-F10)*100'], 1):
        ws_eqb.cell(r, c, v)
    style_row(ws_eqb, r, 7, fill=FILL_SUB, bold=True)
    ws_eqb.cell(r, 4).number_format = '0.00'
    ws_eqb.cell(r, 5).number_format = '0.00%'
    ws_eqb.cell(r, 6).number_format = '0.00%'
    ws_eqb.cell(r, 7).number_format = '+0.00;-0.00;0.00'
    r += 1
    ws_eqb.cell(r, 1, 'Task-Clustered Bootstrap 95% CI (10,000 draws, seed 342):').font = F_BOLD
    ws_eqb.cell(r, 2, float(comp_rows['API']['lower'])).number_format = '+0.00;-0.00;0.00'
    ws_eqb.cell(r, 3, float(comp_rows['API']['upper'])).number_format = '+0.00;-0.00;0.00'
    ws_eqb.cell(r, 4, 'pp (Chat then API RNG sequence in analyze.py)').font = F_SUB

    r += 2
    ws_eqb.cell(r, 1, 'Breakdown by Task Family (API Paired)').font = F_SEC
    r += 1
    for c, h in enumerate(['Family', 'Eligible (n)', 'Targeted (E8)', 'Random Mean', 'E8 %', 'R256 %', 'Gap (pp)'], 1):
        ws_eqb.cell(r, c, h)
    style_header(ws_eqb, r, 7)
    r += 1
    rf_start = r
    for fx in fam_rows:
        vals = [fx['config'], int(fx['paired']), int(fx['target_wrong']), float(fx['random_mean']), f'=C{r}/B{r}', f'=D{r}/B{r}', f'=(E{r}-F{r})*100']
        for c, v in enumerate(vals, 1):
            ws_eqb.cell(r, c, v)
        style_row(ws_eqb, r, 7, fill=FILL_ZEBRA if r % 2 == 0 else None)
        ws_eqb.cell(r, 4).number_format = '0.00'
        ws_eqb.cell(r, 5).number_format = '0.00%'
        ws_eqb.cell(r, 6).number_format = '0.00%'
        ws_eqb.cell(r, 7).number_format = '+0.00;-0.00;0.00'
        r += 1
    for c, v in enumerate(['Total', f'=SUM(B{rf_start}:B{r-1})', f'=SUM(C{rf_start}:C{r-1})', f'=SUM(D{rf_start}:D{r-1})', f'=C{r}/B{r}', f'=D{r}/B{r}', f'=(E{r}-F{r})*100'], 1):
        ws_eqb.cell(r, c, v)
    style_row(ws_eqb, r, 7, fill=FILL_SUB, bold=True)
    ws_eqb.cell(r, 4).number_format = '0.00'
    ws_eqb.cell(r, 5).number_format = '0.00%'
    ws_eqb.cell(r, 6).number_format = '0.00%'
    ws_eqb.cell(r, 7).number_format = '+0.00;-0.00;0.00'

    r += 2
    ws_eqb.cell(r, 1, 'Cumulative Detection Across Ordered Input Prefixes (1..8 inputs)').font = F_SEC
    r += 1
    for c, h in enumerate(['Budget (k)', 'Targeted Hits', 'Random Mean', 'Diff (E-R)', 'LOTO Mixed'], 1):
        ws_eqb.cell(r, c, h)
    style_header(ws_eqb, r, 5)
    r += 1
    loto_mean = sum(float(x['mixed']) for x in held_rows)
    for px in pref_rows:
        k = int(px['budget'])
        vals = [k, int(px['target']), float(px['random_mean']), f'=B{r}-C{r}', loto_mean if k == 8 else '']
        for c, v in enumerate(vals, 1):
            ws_eqb.cell(r, c, v)
        style_row(ws_eqb, r, 5, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_C})
        ws_eqb.cell(r, 3).number_format = '0.00'
        ws_eqb.cell(r, 4).number_format = '+0.00;-0.00;0.00'
        if k == 8:
            ws_eqb.cell(r, 5).number_format = '0.00'
        r += 1
    autofit(ws_eqb)

    # 4. SENSITIVITY
    add_title(ws_sen, 'Exploratory Sensitivity Checks (Table III)',
              'Source: Source_Code/results/robust.csv. Unadjusted for multiplicity (no Holm-Bonferroni correction); 5 of 7 CIs cross zero.')
    for c, h in enumerate(['Analysis', 'Eligible (n)', 'Tasks', 'Targeted %', 'Random %', 'Gap (pp)', '95% CI Low', '95% CI High'], 1):
        ws_sen.cell(4, c, h)
    style_header(ws_sen, 4, 8)
    for r, x in enumerate(rob_rows, 5):
        vals = [x['analysis'], int(x['n']), int(x['tasks']), float(x['E_pct']), float(x['R_pct']), float(x['gap']), float(x['low']), float(x['high'])]
        for c, v in enumerate(vals, 1):
            ws_sen.cell(r, c, v)
        style_row(ws_sen, r, 8, fill=FILL_ZEBRA if r % 2 == 0 else None)
        for c in range(4, 9):
            ws_sen.cell(r, c).number_format = '0.00'
    autofit(ws_sen)

    # 5. QTSPIM_VS_MARS
    add_title(ws_qt, 'Cross-Simulator Verification: QtSpim 9.1.24 vs. MARS 4.5 (O3 Only)',
              'Source: Source_Code/results/qt_summary.csv, qt_asymmetry.csv, qt_differences.csv. 264/267 (98.9%) positions remain MARS-only.')
    q1_hdr = ['Model', 'Slots', 'Pass', 'Failed Test', 'Parse Error', 'Runtime Err', 'Timed Out', 'Match', 'Difference', 'Uncompared']
    for c, h in enumerate(q1_hdr, 1):
        ws_qt.cell(4, c, h)
    style_header(ws_qt, 4, 10)
    r = 5
    for x in qt_sum_rows:
        if x['model'] == 'Total':
            continue
        vals = [x['model'], int(x['slots']), int(x['pass']), int(x['failed_test']), int(x['parse_error']),
                int(x['runtime_error']), int(x['timed_out']), int(x['match']), int(x['difference']), int(x['uncompared'])]
        for c, v in enumerate(vals, 1):
            ws_qt.cell(r, c, v)
        style_row(ws_qt, r, 10, fill=FILL_ZEBRA if r % 2 == 0 else None)
        r += 1
    ws_qt.cell(r, 1, 'Total')
    for c in range(2, 11):
        col = get_column_letter(c)
        ws_qt.cell(r, c, f'=SUM({col}5:{col}9)')
    style_row(ws_qt, r, 10, fill=FILL_SUB, bold=True)
    ws_qt.cell(r + 1, 1, 'Comparable match rate (Match / (Match+Diff)):').font = F_BOLD
    ws_qt.cell(r + 1, 2, '=H10/(H10+I10)').number_format = '0.00%'
    ws_qt.cell(r + 1, 2).font = F_BOLD

    r += 3
    ws_qt.cell(r, 1, 'Full Cross-Tabulation (Table IV -- 1,347 API Slots, 1,248 Unique Programs)').font = F_SEC
    r += 1
    for c, h in enumerate(['QtSpim Status', 'MARS Category', 'Comparison', 'Unique Prog.', 'API Slots', 'Interpretation'], 1):
        ws_qt.cell(r, c, h)
    style_header(ws_qt, r, 6)
    r += 1
    rc_start = r
    for x in qt_asym_rows:
        for c, v in enumerate([x['qtspim_status'], x['mars_category'], x['comparison'], int(x['unique_programs']), int(x['api_slots']), x['interpretation']], 1):
            ws_qt.cell(r, c, v)
        style_row(ws_qt, r, 6, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_L, 2: AL_L, 3: AL_C, 6: AL_L})
        r += 1
    ws_qt.cell(r, 1, 'Total')
    ws_qt.cell(r, 4, f'=SUM(D{rc_start}:D{r-1})')
    ws_qt.cell(r, 5, f'=SUM(E{rc_start}:E{r-1})')
    style_row(ws_qt, r, 6, fill=FILL_SUB, bold=True)

    r += 2
    ws_qt.cell(r, 1, 'All 7 Value-Difference Slots (6 Unique Programs -- All Undefined OOB or Uninitialized Reads)').font = F_SEC
    r += 1
    for c, h in enumerate(['Slot', 'File', 'QtSpim Output', 'MARS Output', 'Expected', 'Hash (prefix)'], 1):
        ws_qt.cell(r, c, h)
    style_header(ws_qt, r, 6)
    r += 1
    for x in qt_diff_rows:
        for c, v in enumerate([x['slot'], x['file'], x['QtSpim'], x['MARS'], x['expected'], x['hash'][:16]], 1):
            ws_qt.cell(r, c, v)
        style_row(ws_qt, r, 6, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={c: AL_L for c in range(1, 7)})
        r += 1
    autofit(ws_qt, max_w=46)

    # 6. BUG_TAXONOMY
    add_title(ws_tax, 'Bug Taxonomy -- All 682 Failing/Rejected API Slots (1,347 - 665)',
              'Source: Evidence/Bug_Taxonomy.csv (v3: 29 manually audited, 0 unresolved exceptions, 311 secondary tags) + MIPS_Root_Cause_Audit.zip cross-check.')
    for c, h in enumerate(['Bug Class (v3 Primary)', 'Project 5 Category', 'Slots', '% of 682', 'Verified Example(s)', 'Notes'], 1):
        ws_tax.cell(4, c, h)
    style_header(ws_tax, 4, 6)
    r = 5
    for x in tax_sum_rows:
        for c, v in enumerate([x['bug_class'], x['project5_category'], int(x['count']), f'=C{r}/$C$18', x['example_slot'], x['note']], 1):
            ws_tax.cell(r, c, v)
        style_row(ws_tax, r, 6, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_L, 2: AL_L, 3: AL_R, 4: AL_R, 5: AL_L, 6: AL_L})
        ws_tax.cell(r, 4).number_format = '0.00%'
        r += 1
    ws_tax.cell(r, 1, 'Total Failing/Rejected API Slots')
    ws_tax.cell(r, 2, '1,347 extracted - 665 full pass')
    ws_tax.cell(r, 3, '=SUM(C5:C17)')
    ws_tax.cell(r, 4, '=SUM(D5:D17)').number_format = '0.00%'
    ws_tax.cell(r, 5, 'GPT-6.3: 0 failures')
    ws_tax.cell(r, 6, '=C18-(Funnel!F14-Funnel!K14)')
    style_row(ws_tax, r, 6, fill=FILL_SUB, bold=True, align_map={1: AL_L, 2: AL_L, 3: AL_R, 4: AL_R, 5: AL_L, 6: AL_R})

    r += 2
    ws_tax.cell(r, 1, 'RCA Cross-Check of the 70 Trapping add/sub/neg Slots (MIPS_Root_Cause_Audit.zip)').font = F_SEC
    r += 1
    for c, h in enumerate(['RCA Resolved Cause', 'Slots', '% of 70', 'Representative Example(s)'], 1):
        ws_tax.cell(r, c, h)
    style_header(ws_tax, r, 4)
    r += 1
    rca_start = r
    rca_rows = [
        ('Arithmetic overflow (add/addi/sub/neg)', 57, 'Cohere_A1_R01, Cohere_L3_R08 (neg INT_MIN), Q4096_L6_R07'),
        ('Runtime misaligned word access', 6, 'Cohere_V1_R06 (3*$a1), Qoff_R3_R01, Qoff_V3_R05/R07, Qoff_A6_R07/R10'),
        ('Other invalid/out-of-range pointer', 3, 'Qoff_V2_R01/R09 (5*$a0+4*$t0), Q8192_R3_R06 (sll $a0,2)'),
        ('Stack underflow / overflow / offset', 4, 'Cohere_V6_R08, Qoff_P5_R02/R03/R10'),
    ]
    for lbl, cnt, ex in rca_rows:
        ws_tax.cell(r, 1, lbl)
        ws_tax.cell(r, 2, cnt)
        ws_tax.cell(r, 3, f'=B{r}/$B${rca_start+4}').number_format = '0.0%'
        ws_tax.cell(r, 4, ex)
        style_row(ws_tax, r, 4, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_L, 4: AL_L})
        r += 1
    ws_tax.cell(r, 1, 'Total (matches v3 Trapping add/sub/neg)')
    ws_tax.cell(r, 2, f'=SUM(B{rca_start}:B{r-1})')
    ws_tax.cell(r, 3, f'=SUM(C{rca_start}:C{r-1})').number_format = '0.0%'
    ws_tax.cell(r, 4, 'Plus 1 observed byte load: Gemini_L2_R04 (lb); 0 syscall instructions in 1,347 files')
    style_row(ws_tax, r, 4, fill=FILL_SUB, bold=True, align_map={1: AL_L, 4: AL_L})
    autofit(ws_tax, max_w=52)

    # 7. DELAY_MODEL
    add_title(ws_dly, 'Single-Cycle Delay Model (800 ps P&H Fig. 4.26; Static & Traced Dynamic)',
              'Source: Source_Code/results/delay_model.csv, delay_summary.csv, dynamic_delay_model.csv.')
    dm_hdr = ['Task', 'Family', 'Total Lines', 'Delay NOPs', 'Eff. Instr.', 'Loads', 'Stores', 'Br./Jumps', 'ALU/Shifts', 'Mul/Div', 'Static (ns)']
    for c, h in enumerate(dm_hdr, 1):
        ws_dly.cell(4, c, h)
    style_header(ws_dly, 4, 11)
    r = 5
    for x in dm_rows:
        vals = [x['task'], x['family'], int(x['total_lines']), int(x['delay_slot_nops']), int(x['effective_static_instr']),
                int(x['loads']), int(x['stores']), int(x['branches_jumps']), int(x['alu_shifts']), int(x['mul_div_ops']), f'=E{r}*0.8']
        for c, v in enumerate(vals, 1):
            ws_dly.cell(r, c, v)
        style_row(ws_dly, r, 11, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_L, 2: AL_C})
        ws_dly.cell(r, 11).number_format = '0.00'
        r += 1

    r += 1
    ws_dly.cell(r, 1, 'Reference Per-Family Summary (Live Formulas)').font = F_SEC
    r += 1
    for c, h in enumerate(['Family', 'Tasks', 'Mean Instr.', 'Mean Static (ns)', 'Min Static (ns)', 'Max Static (ns)'], 1):
        ws_dly.cell(r, c, h)
    style_header(ws_dly, r, 6)
    r += 1
    actual_order = [x['family'] for x in dm_rows]
    for fk in ['A', 'L', 'V', 'P', 'R']:
        idxs = [5 + i for i, f in enumerate(actual_order) if f == fk]
        r1, r2 = min(idxs), max(idxs)
        vals = [fk, f'=COUNTIF($B$5:$B$34,"{fk}")', f'=AVERAGEIF($B$5:$B$34,"{fk}",$E$5:$E$34)',
                f'=AVERAGEIF($B$5:$B$34,"{fk}",$K$5:$K$34)', f'=MIN(K{r1}:K{r2})', f'=MAX(K{r1}:K{r2})']
        for c, v in enumerate(vals, 1):
            ws_dly.cell(r, c, v)
        style_row(ws_dly, r, 6, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_C})
        for c in [3, 4, 5, 6]:
            ws_dly.cell(r, c).number_format = '0.00'
        r += 1

    r += 1
    ws_dly.cell(r, 1, 'Static Body Latency Across All 1,565 Full-Bank Passers').font = F_SEC
    r += 1
    for c, h in enumerate(['Condition', 'Full Pass (n)', 'Mean Eff. Instr.', 'Mean Static (ns)', 'Mean Loads/Stores', 'Mean Br./Jumps', '% w/ Mul/Div'], 1):
        ws_dly.cell(r, c, h)
    style_header(ws_dly, r, 7)
    r += 1
    ds_start = r
    for x in ds_rows:
        vals = [x['config'], int(x['full_pass_n']), float(x['mean_eff_instr']), float(x['mean_static_ns']),
                float(x['mean_loads_stores']), float(x['mean_branches_jumps']), float(x['pct_with_mul_div'])]
        for c, v in enumerate(vals, 1):
            ws_dly.cell(r, c, v)
        style_row(ws_dly, r, 7, fill=FILL_ZEBRA if r % 2 == 0 else None)
        for c in [3, 4, 5, 6]:
            ws_dly.cell(r, c).number_format = '0.00'
        ws_dly.cell(r, 7).number_format = '0.0'
        r += 1
    passers_total_row = r
    ws_dly.cell(r, 1, 'Total Full Passers')
    ws_dly.cell(r, 2, f'=SUM(B{ds_start}:B{r-1})')
    style_row(ws_dly, r, 7, fill=FILL_SUB, bold=True)

    r += 2
    ws_dly.cell(r, 1, 'Exact Traced Dynamic Instruction Counts & 32-Cycle multu Sensitivity').font = F_SEC
    r += 1
    for c, h in enumerate(['Task', 'Family', 'Input Case', 'Dyn. Instr.', 'Loop Iters', 'Mul/Div Exec', '1-cyc (ns)', 'mult-32 (ns)', 'Notes'], 1):
        ws_dly.cell(r, c, h)
    style_header(ws_dly, r, 9)
    r += 1
    for x in dyn_rows:
        vals = [x['task'], x['family'], x['input_case'], int(x['dynamic_instr']), int(x['loop_iters']),
                int(x['mul_div_exec']), f'=D{r}*0.8', f'=(D{r}-F{r}+F{r}*32)*0.8', x['notes']]
        for c, v in enumerate(vals, 1):
            ws_dly.cell(r, c, v)
        style_row(ws_dly, r, 9, fill=FILL_ZEBRA if r % 2 == 0 else None, align_map={1: AL_C, 2: AL_C, 3: AL_L, 9: AL_L})
        ws_dly.cell(r, 7).number_format = '0.0'
        ws_dly.cell(r, 8).number_format = '0.0'
        r += 1
    autofit(ws_dly, max_w=46)

    # 8. REPRODUCIBILITY
    add_title(ws_rep, 'Reproducibility, Provenance, Model Versions, and Licensing',
              'Exact metadata verified from raw collection manifests and SHA256SUMS.txt.')
    for c, h in enumerate(['Item', 'Value / Setting', 'Dates / Version', 'License / Terms', 'Notes'], 1):
        ws_rep.cell(4, c, h)
    style_header(ws_rep, 4, 5)
    rep_data = [
        ('GPT Light / Medium / High', 'GPT-6.3 (chat UI, 30 batches x 30 tasks)', 'Dec 15-16, 2026', 'Commercial (closed)', 'Shared context; no snapshot/seed/temp; 276/900 duplicates'),
        ('Gemini', 'gemini-3.1-flash-lite (300 API calls)', 'Dec 17-18, 2026 UTC', 'Commercial (closed)', 'temp=0.2, top_p=0.95, max_tokens=4096, no seed; all raw'),
        ('Cohere', 'command-a-03-2025 (300 API calls)', 'Dec 17-18, 2026 UTC', 'Open (CC-BY-NC 4.0)', 'temp=0.2, top_p=0.95, max_tokens=4096, n omitted (HTTP 422); all fenced'),
        ('Q4096 on', 'qwen/qwen4-35b-a3b (300 API calls)', 'Dec 17-18, 2026 UTC', 'Open (Apache 2.0)', 'max_tokens=4096, thinking on; 2 uncertain, 114 length, 88 empty'),
        ('Q8192 on', 'qwen/qwen4-35b-a3b (300 API calls)', 'Dec 17-18, 2026 UTC', 'Open (Apache 2.0)', 'max_tokens=8192, thinking on; 26 length, 22 empty, 3402.3 avg reas. tok'),
        ('Q8192 off', 'qwen/qwen4-35b-a3b (300 API calls)', 'Dec 17-18, 2026 UTC', 'Open (Apache 2.0)', 'max_tokens=8192, enable_thinking=false; 1 length, 0 empty'),
        ('Primary Simulator', 'MARS 4.5 (Mars4_5.jar)', 'Vollmar & Sanderson 2006', 'MARS academic', 'Pseudo-ops on, delayed branching off, 8,192-step limit'),
        ('Cross-Simulator', 'QtSpim 9.1.24 (native Linux)', 'Larus SPIM', 'BSD', 'O3 only (1,347 API + 900 chat + 30 controls); E8/R256 MARS-only'),
        ('Bootstrap Method', '10,000 task-clustered draws', 'seed 342', 'N/A', 'analyze.py runs RNG sequentially across Chat then API'),
        ('Verification Script', 'python -B verify.py', 'Final repo root', 'Team academic', 'Checks SHA-256 sums, CSV invariants, PDF pages, XLSX formulas'),
        ('Pilot Excluded', 'Dec 8 450-slot pilot (512-tok cap)', 'Dec 8, 2026', 'Internal', 'Excluded in full from 2,400-slot final study'),
        ('Unexecuted Extensions', 'Extensions_Kit/ + harness_v2_strict.py', 'Templates only', 'Team academic', 'Plain prompts, REC/MEM/SYS tasks, 3-round repair (no API keys)'),
    ]
    for i, row_vals in enumerate(rep_data, 5):
        for c, v in enumerate(row_vals, 1):
            ws_rep.cell(i, c, v)
        style_row(ws_rep, i, 5, fill=FILL_ZEBRA if i % 2 == 0 else None, align_map={c: AL_L for c in range(1, 6)})
    autofit(ws_rep, max_w=56)

    # 9. SUMMARY
    add_title(ws_sum, 'ECE342 Project 5 -- Executive Summary Dashboard (Verified)',
              'Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in AI-Generated MIPS32 Procedures (Nile University, Fall 2026)')
    for c, h in enumerate(['Metric', 'Value', 'Source / Formula', 'Status / Context'], 1):
        ws_sum.cell(4, c, h)
    style_header(ws_sum, 4, 4)

    sum_kpis = [
        ('Total Planned Slots', '=Funnel!C15', 'Funnel!C15', '900 chat + 1,500 API (8 conditions x 300)', None),
        ('Slots Returning Data', '=Funnel!D15', 'Funnel!D15', '2 Q4096 ambiguous timeouts', None),
        ('Extracted Code (All)', '=Funnel!F15', 'Funnel!F15', '1,347 API; 900 chat', None),
        ('Assembled in MARS 4.5 (All)', '=Funnel!G15', 'Funnel!G15', '1,240 API; 900 chat', None),
        ('API O3 Pass', '=Funnel!H14', 'Funnel!H14', '58.1% of 1,500 planned API slots', None),
        ('API O3 pass@1 (%)', '=Funnel!L14', 'Funnel!L14', 'O3 / 1,500 planned', '0.0%'),
        ('API O3+E8 Pass', '=Funnel!I14', 'Funnel!I14', '190 O3 passers lost at E8', None),
        ('API O3+E8 pass@1 (%)', '=Funnel!M14', 'Funnel!M14', 'O3+E8 / 1,500 planned', '0.0%'),
        ('API All-267 Full Pass', '=Funnel!K14', 'Funnel!K14', '16 additional R256-only failures', None),
        ('API Full-Bank pass@1 (%)', '=Funnel!N14', 'Funnel!N14', 'Range: 22.3% (Cohere) to 78.0% (Gemini)', '0.0%'),
        ('Paired API Eligible (n)', '=Equal_Budget!B10', 'Equal_Budget!B10', 'Clean PW words on all 264 extra cases', None),
        ('Targeted E8 Detections', '=Equal_Budget!C10', 'Equal_Budget!C10', '12.32% of 771', None),
        ('Random Mean Detections (32x8)', '=Equal_Budget!D10', 'Equal_Budget!D10', '11.10% of 771', '0.00'),
        ('Equal-Budget Gap D (pp)', '=Equal_Budget!G10', 'Equal_Budget!G10', '95% CI: [-0.59, +3.14] pp (seed 342)', '+0.00;-0.00;0.00'),
        ('QtSpim API Slots (O3 only)', '=QtSpim_vs_MARS!B10', 'QtSpim_vs_MARS!B10', '1,248 unique programs; 30/30 controls', None),
        ('QtSpim Comparable Match Rate', '=QtSpim_vs_MARS!B11', 'QtSpim_vs_MARS!B11', '1,137/1,144 exact (incl. 294 shared failures)', '0.00%'),
        ('QtSpim Value Differences (slots)', '=QtSpim_vs_MARS!I10', 'QtSpim_vs_MARS!I10', '6 unique programs (5 OOB + 1 uninit lb)', None),
        ('Bug Taxonomy Total (API fails)', '=Bug_Taxonomy!C18', 'Bug_Taxonomy!C18', '1,347 extracted - 665 full pass = 682', None),
        ('Taxonomy Audit Check (diff=0)', '=Bug_Taxonomy!C18-(Funnel!F14-Funnel!K14)', 'Cross-sheet check', 'Must equal 0', None),
        ('Full Passers in Delay Model', f'=Delay_Model!B{passers_total_row}', f'Delay_Model!B{passers_total_row}', 'Matches Funnel!K15 (1,565)', None),
    ]
    for i, (lbl, val, src, note, fmt) in enumerate(sum_kpis, 5):
        ws_sum.cell(i, 1, lbl)
        cv = ws_sum.cell(i, 2, val)
        ws_sum.cell(i, 3, src)
        ws_sum.cell(i, 4, note)
        style_row(ws_sum, i, 4, fill=FILL_ZEBRA if i % 2 == 0 else None, align_map={1: AL_L, 2: AL_R, 3: AL_C, 4: AL_L})
        if fmt:
            cv.number_format = fmt
    autofit(ws_sum, max_w=50)

    # 10-13. Raw audit sheets
    def dump_csv_sheet(ws, rows, freeze='A2'):
        if not rows:
            return
        hdr = list(rows[0].keys())
        for c, h in enumerate(hdr, 1):
            ws.cell(1, c, h)
        style_header(ws, 1, len(hdr))
        for ri, row in enumerate(rows, 2):
            for ci, h in enumerate(hdr, 1):
                v = row[h]
                if v != '' and v is not None:
                    try:
                        if v.isdigit() and len(v) < 12:
                            v = int(v)
                        elif len(v) < 18 and v.replace('.', '', 1).replace('-', '', 1).isdigit() and '.' in v:
                            v = float(v)
                    except Exception:
                        pass
                ws.cell(ri, ci, v)
        ws.freeze_panes = freeze

    dump_csv_sheet(ws_sl, slots, 'D2')
    dump_csv_sheet(ws_bl, tax_ledger, 'B2')
    dump_csv_sheet(ws_bt, by_task_rows, 'C2')
    dump_csv_sheet(ws_lit, lit_rows, 'A2')
    autofit(ws_bt, max_w=24)
    autofit(ws_lit, max_w=54)

    wb.save(OUT)
    print(f'Saved {OUT} ({OUT.stat().st_size:,} bytes, {len(wb.sheetnames)} sheets)')
    print('Sheets:', wb.sheetnames)


if __name__ == '__main__':
    main()
