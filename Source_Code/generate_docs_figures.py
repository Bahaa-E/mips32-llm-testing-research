"""Generate 10 publication-quality figures (PNG 300 DPI + SVG) directly from archived CSVs into docs/figures/."""
import csv
from collections import Counter, defaultdict
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
RES = HERE / 'results'
EV = REPO / 'Evidence'
OUT = REPO / 'docs' / 'figures'
OUT.mkdir(parents=True, exist_ok=True)


def read_csv(p):
    with open(p, encoding='utf-8') as f:
        return list(csv.DictReader(f))


# Accessible, clean academic palette
C_NAVY   = '#0F172A'
C_SLATE  = '#475569'
C_BLUE   = '#0284C7'
C_SKY    = '#38BDF8'
C_TEAL   = '#0D9488'
C_GREEN  = '#16A34A'
C_ORANGE = '#D97706'
C_RED    = '#DC2626'
C_PURPLE = '#7C3AED'
C_GRAY   = '#94A3B8'

plt.rcParams.update({
    'font.family': 'DejaVu Sans',
    'font.size': 9.5,
    'axes.titlesize': 11.5,
    'axes.titleweight': 'bold',
    'axes.labelsize': 9.5,
    'xtick.labelsize': 8.5,
    'ytick.labelsize': 8.5,
    'legend.fontsize': 8.5,
    'axes.spines.top': False,
    'axes.spines.right': False,
    'axes.edgecolor': '#334155',
    'axes.linewidth': 0.8,
    'figure.facecolor': 'white',
    'axes.facecolor': 'white',
    'svg.fonttype': 'none',
    'savefig.bbox': 'tight',
    'savefig.pad_inches': 0.14,
})


def save(fig, name):
    fig.savefig(OUT / f'{name}.png', dpi=300)
    fig.savefig(OUT / f'{name}.svg', format='svg')
    plt.close(fig)
    print(f'Saved docs/figures/{name}.png & .svg')


def main():
    slots = read_csv(RES / 'slots.csv')
    sum_map = {r['config']: r for r in read_csv(RES / 'summary.csv')}
    mxf = read_csv(RES / 'model_x_family.csv')
    comp = {r['group']: r for r in read_csv(RES / 'comparison.csv')}
    fam_rows = read_csv(RES / 'families.csv')
    pref = read_csv(RES / 'prefix.csv')
    rob = read_csv(RES / 'robust.csv')
    qt_asym = read_csv(RES / 'qt_asymmetry.csv')
    tax_sum = read_csv(RES / 'bug_taxonomy_summary.csv')
    dm = read_csv(RES / 'delay_model.csv')
    ds = read_csv(RES / 'delay_summary.csv')
    dyn = read_csv(RES / 'dynamic_delay_model.csv')

    api_cfgs = ['Gemini', 'Q8192', 'Q4096', 'Qoff', 'Cohere']
    all_cfgs = ['GPT_Light', 'GPT_Medium', 'GPT_High'] + api_cfgs
    labels_cfg = {
        'GPT_Light': 'GPT-6.3 Light (chat)',
        'GPT_Medium': 'GPT-6.3 Med. (chat)',
        'GPT_High': 'GPT-6.3 High (chat)',
        'Gemini': 'Gemini 3.1 FL (API)',
        'Q8192': 'Qwen4 8k On (API)',
        'Q4096': 'Qwen4 4k On (API)',
        'Qoff': 'Qwen4 8k Off (API)',
        'Cohere': 'Cohere Cmd-A (API)',
    }
    full_c = Counter(s['config'] for s in slots if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267)

    # 1. Collection & Processing Funnel
    stages = ['Planned', 'Received', 'Non-empty', 'Extracted', 'Assembled\n(MARS)', 'O3 Pass', 'O3+E8 Pass', 'All 267\nPass']
    chat_vals = [900, 900, 900, 900, 900, 900, 900, 900]
    api_s = [s for s in slots if not s['config'].startswith('GPT')]
    api_vals = [
        1500,
        sum(1 for s in api_s if s['status'] != 'uncertain'),
        sum(1 for s in api_s if s['bytes'] and int(s['bytes']) > 0),
        sum(1 for s in api_s if s['code_sha256']),
        sum(1 for s in api_s if s['MARS'] == 'assembled'),
        sum(1 for s in api_s if s['ordinary'] == 'PPP'),
        sum(1 for s in api_s if s['ordinary'] + s['targeted'] == 'P' * 11),
        sum(1 for s in api_s if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267),
    ]
    x = np.arange(len(stages))
    fig, ax = plt.subplots(figsize=(9.2, 4.4))
    ax.bar(x, chat_vals, width=0.62, color='#CBD5E1', edgecolor='white', label='Shared-context chat batches (GPT-6.3, n=900)')
    ax.bar(x, api_vals, width=0.62, bottom=chat_vals, color=C_BLUE, edgecolor='white', label='Independent API calls (n=1,500)')
    for xi, cv, av in zip(x, chat_vals, api_vals):
        ax.text(xi, cv + av + 35, f'{cv+av:,}', ha='center', va='bottom', fontsize=8.5, fontweight='bold', color=C_NAVY)
        ax.text(xi, cv + av / 2, f'{av:,}', ha='center', va='center', fontsize=7.8, color='white', fontweight='bold')
    ax.set_xticks(x); ax.set_xticklabels(stages)
    ax.set_ylim(0, 2750)
    ax.set_ylabel('Response slots')
    ax.set_title('Collection and Evaluation Attrition Funnel (2,400 Planned Slots)', loc='left', pad=10)
    ax.legend(frameon=False, loc='upper right')
    ax.grid(axis='y', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    save(fig, '01_collection_funnel')

    # 2. Extraction & Assembly by Configuration
    fig, ax = plt.subplots(figsize=(9.0, 4.6))
    y = np.arange(len(all_cfgs))[::-1]
    h = 0.26
    ax.barh(y + h, [300]*len(all_cfgs), height=h, color='#CBD5E1', label='Planned (300)')
    ax.barh(y, [int(sum_map[c]['extracted']) for c in all_cfgs], height=h, color=C_SKY, label='Extracted code')
    ax.barh(y - h, [int(sum_map[c]['assembled']) for c in all_cfgs], height=h, color=C_NAVY, label='Assembled in MARS 4.5')
    for yi, c in zip(y, all_cfgs):
        ax.text(int(sum_map[c]['extracted']) + 3, yi, sum_map[c]['extracted'], va='center', fontsize=7.8, color=C_BLUE, fontweight='bold')
        ax.text(int(sum_map[c]['assembled']) + 3, yi - h, sum_map[c]['assembled'], va='center', fontsize=7.8, color=C_NAVY, fontweight='bold')
    ax.axhline(4.5, color='#64748B', linestyle='--', linewidth=0.9)
    ax.set_yticks(y); ax.set_yticklabels([labels_cfg[c] for c in all_cfgs])
    ax.set_xlim(0, 340); ax.set_xlabel('Slots (of 300 planned per condition)')
    ax.set_title('Code Extraction and MARS 4.5 Assembly Success by Configuration', loc='left', pad=10)
    ax.legend(frameon=False, loc='lower right', ncol=3)
    ax.grid(axis='x', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    save(fig, '02_extraction_assembly_by_config')

    # 3. Ordinary vs Targeted vs Full-Bank pass@1
    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(8.8, 5.2), gridspec_kw={'height_ratios': [1, 1.9], 'hspace': 0.42})
    for ax, group, title in [(ax1, all_cfgs[:3], 'Shared-Context Chat Batches (n=300/tier)'),
                              (ax2, all_cfgs[3:], 'Independent API Calls (n=300/condition)')]:
        yy = np.arange(len(group))[::-1]
        for i, (key, lbl, col) in enumerate([('ordinary_pass', 'O3 (3 ordinary)', C_SKY),
                                              ('all11_pass', 'O3+E8 (11 tests)', C_BLUE),
                                              ('full', 'All 267 tests', C_NAVY)]):
            vals = [100*(full_c[c] if key=='full' else int(sum_map[c][key]))/300 for c in group]
            ax.barh(yy + (1-i)*0.25, vals, height=0.25, color=col, label=lbl, edgecolor='white')
            if key == 'full':
                for yi, v in zip(yy, vals):
                    ax.text(v + 1.2, yi - 0.25, f'{v:.1f}%', va='center', fontsize=8, fontweight='bold', color=C_NAVY)
        ax.set_yticks(yy); ax.set_yticklabels([labels_cfg[c] for c in group])
        ax.set_xlim(0, 112); ax.set_title(title, loc='left', fontsize=10, pad=5)
        ax.grid(axis='x', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    ax2.set_xlabel('First-attempt pass@1 (% of 300 planned slots)')
    handles, lbls = ax1.get_legend_handles_labels()
    fig.legend(handles, lbls, loc='upper center', bbox_to_anchor=(0.55, 1.01), ncol=3, frameon=False)
    save(fig, '03_ordinary_vs_targeted_pass1')

    # 4. Model x Family Heatmap
    cfgs_hm = all_cfgs + ['API_Subtotal']
    lbls_hm = [labels_cfg[c] for c in all_cfgs] + ['API Mean (n=300/fam)']
    fams = ['A', 'L', 'V', 'P', 'R']
    lut = {(r['config'], r['family']): float(r['pass1_full267_pct']) for r in mxf}
    grid = np.array([[lut[(c, f)] for f in fams] for c in cfgs_hm])
    fig, ax = plt.subplots(figsize=(7.6, 5.2))
    im = ax.imshow(grid, cmap='YlGnBu', aspect='auto', vmin=0, vmax=100)
    ax.set_xticks(range(5)); ax.set_xticklabels(['Arithmetic (A)', 'Loops (L)', 'Vectors (V)', 'Procedures (P)', 'Remaining (R)'])
    ax.set_yticks(range(len(cfgs_hm))); ax.set_yticklabels(lbls_hm)
    ax.axhline(2.5, color='#0F172A', lw=1.4); ax.axhline(7.5, color='#0F172A', lw=1.4)
    for i in range(len(cfgs_hm)):
        for j in range(5):
            v = grid[i, j]
            ax.text(j, i, f'{v:.1f}%', ha='center', va='center', fontsize=8.5,
                    color='white' if v >= 58 else '#0F172A', fontweight='bold' if i == 8 else 'normal')
    cb = fig.colorbar(im, ax=ax, pad=0.03); cb.set_label('Full-bank (267-case) pass@1 (%)')
    ax.set_title('Full-Bank pass@1 by Configuration and Task Family', loc='left', pad=10)
    for sp in ax.spines.values(): sp.set_visible(False)
    save(fig, '04_model_x_family_heatmap')

    # 5. Targeted vs Random Detection (per model & per family)
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.8, 4.1))
    m_lbls = ['Gemini\n(n=248)', 'Cohere\n(n=90)', 'Q4096\n(n=130)', 'Q8192\n(n=194)', 'Qoff\n(n=109)']
    m_keys = ['Gemini', 'Cohere', 'Q4096', 'Q8192', 'Qoff']
    xm = np.arange(len(m_keys))
    ax1.bar(xm - 0.18, [int(sum_map[k]['target_wrong']) for k in m_keys], 0.36, color=C_ORANGE, label='Targeted (E8)')
    ax1.bar(xm + 0.18, [float(sum_map[k]['random_mean']) for k in m_keys], 0.36, color=C_BLUE, label='Random mean (32×8)')
    ax1.set_xticks(xm); ax1.set_xticklabels(m_lbls, fontsize=8)
    ax1.set_ylabel('Procedures flagged (wrong word)'); ax1.set_title('By API Condition (n=771 paired)', loc='left', fontsize=10)
    ax1.legend(frameon=False); ax1.grid(axis='y', linestyle=':', alpha=0.5); ax1.set_axisbelow(True)

    f_map = {r['config']: r for r in fam_rows}
    f_keys = ['A', 'L', 'V', 'P', 'R']
    f_lbls = [f"{k}\n(n={f_map[k]['paired']})" for k in f_keys]
    xf = np.arange(5)
    ax2.bar(xf - 0.18, [int(f_map[k]['target_wrong']) for k in f_keys], 0.36, color=C_ORANGE, label='Targeted (E8)')
    ax2.bar(xf + 0.18, [float(f_map[k]['random_mean']) for k in f_keys], 0.36, color=C_BLUE, label='Random mean (32×8)')
    ax2.set_xticks(xf); ax2.set_xticklabels(f_lbls, fontsize=8)
    ax2.set_title('By Task Family (n=771 paired)', loc='left', fontsize=10)
    ax2.grid(axis='y', linestyle=':', alpha=0.5); ax2.set_axisbelow(True)
    save(fig, '05_targeted_vs_random_detection')

    # 6. Detection by Budget (1..8)
    k = [int(r['budget']) for r in pref]
    t = [int(r['target']) for r in pref]
    rm = [float(r['random_mean']) for r in pref]
    fig, ax = plt.subplots(figsize=(7.6, 4.1))
    ax.plot(k, t, '-o', color=C_ORANGE, lw=2.2, ms=6.5, label='Targeted (E8)')
    ax.plot(k, rm, '--s', color=C_BLUE, lw=2.0, ms=6.0, label='Random mean (32×8)')
    for ki, ti, ri in [(2, t[1], rm[1]), (4, t[3], rm[3]), (8, t[7], rm[7])]:
        ax.annotate(f'{ti}', (ki, ti), xytext=(0, 8 if ti>=ri else -13), textcoords='offset points', ha='center', fontsize=8.5, fontweight='bold', color=C_ORANGE)
        ax.annotate(f'{ri:.1f}', (ki, ri), xytext=(0, -13 if ti>=ri else 8), textcoords='offset points', ha='center', fontsize=8.2, color=C_BLUE)
    ax.set_xticks(k); ax.set_ylim(25, 108)
    ax.set_xlabel('Ordered input budget (extra test cases beyond O3)')
    ax.set_ylabel('Wrong-word detections (out of 771 paired API)')
    ax.set_title('Cumulative Wrong-Word Detection by Test Budget', loc='left', pad=10)
    ax.legend(frameon=False, loc='lower right')
    ax.grid(axis='y', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    save(fig, '06_detection_by_budget')

    # 7. Bootstrap CI & Sensitivity
    s_lbls = ['API Primary (n=771)'] + [f"{r['analysis']} (n={r['n']})" for r in rob]
    s_gaps = [float(comp['API']['gap_pp'])] + [float(r['gap']) for r in rob]
    s_los  = [float(comp['API']['lower'])] + [float(r['low']) for r in rob]
    s_his  = [float(comp['API']['upper'])] + [float(r['high']) for r in rob]
    yy = np.arange(len(s_lbls))[::-1]
    fig, ax = plt.subplots(figsize=(8.4, 4.6))
    ax.axvline(0, color='#334155', linestyle='--', lw=1.1)
    for i, (yi, g, lo, hi) in enumerate(zip(yy, s_gaps, s_los, s_his)):
        col = C_ORANGE if i == 0 else (C_BLUE if lo > 0 else '#64748B')
        ax.plot([lo, hi], [yi, yi], color=col, lw=2.8 if i==0 else 1.8, solid_capstyle='round')
        ax.plot(g, yi, 'o', color=col, ms=7.5 if i==0 else 5.5, zorder=3)
        ax.text(8.4, yi, f'{g:+.2f} pp  [{lo:+.2f}, {hi:+.2f}]', va='center', ha='right', fontsize=8.0,
                fontweight='bold' if i==0 else 'normal', color=C_NAVY)
    ax.axhline(yy[0]-0.5, color='#CBD5E1', lw=0.9)
    ax.set_yticks(yy); ax.set_yticklabels(s_lbls)
    ax.set_xlim(-2.0, 8.6)
    ax.set_xlabel('Targeted minus random detection gap (percentage points; 95% task-clustered bootstrap CI)')
    ax.set_title('Equal-Budget Detection Gap and Exploratory Sensitivity Checks', loc='left', pad=10)
    ax.grid(axis='x', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    save(fig, '07_bootstrap_ci_sensitivity')

    # 8. MARS vs QtSpim Cross-Verification (1,347 API slots, O3 only)
    cats = ['Pass match\n(exact)', 'Shared fail\nmatch (exact)', 'Both parse\nerror', 'MARS-only\nparse (Qt err)',
            'QtSpim-only\nparse (MARS rej)', 'MARS L vs\nQt timeout', 'MARS L vs\nQt runtime err', 'Both runtime\nexception',
            'Value diff\n(OOB / uninit lb)', 'Other\nuncompared']
    vals = [843, 294, 89, 28, 18, 22, 22, 21, 7, 3]
    cols = [C_GREEN, C_TEAL, '#94A3B8', C_ORANGE, '#F59E0B', C_SKY, C_BLUE, C_PURPLE, C_RED, '#64748B']
    fig, ax = plt.subplots(figsize=(9.0, 4.6))
    yc = np.arange(len(cats))[::-1]
    ax.barh(yc, vals, color=cols, height=0.68, edgecolor='white')
    for yi, v in zip(yc, vals):
        ax.text(v + 12, yi, f'{v:,} ({100*v/1347:.1f}%)', va='center', fontsize=8.2, color=C_NAVY, fontweight='bold' if v in (843,294,7) else 'normal')
    ax.set_yticks(yc); ax.set_yticklabels(cats)
    ax.set_xlim(0, 990)
    ax.set_xlabel('API response slots (n = 1,347; O3 ordinary cases only)')
    ax.set_title('QtSpim 9.1.24 vs. MARS 4.5 Cross-Verification (99.39% Match on 1,144 Comparable)', loc='left', pad=10)
    ax.grid(axis='x', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    save(fig, '08_mars_vs_qtspim')

    # 9. Error Category Distribution (682 slots)
    nz = sorted([r for r in tax_sum if int(r['count']) > 0], key=lambda r: int(r['count']), reverse=True)
    t_lbls = [r['bug_class'].replace(' (wrong word)', '').replace('Exception (trapping add/sub/neg)', 'Trapping add/sub/neg*') for r in nz]
    t_cnts = [int(r['count']) for r in nz]
    t_cols = [C_BLUE, C_ORANGE, C_RED, C_PURPLE, C_TEAL, C_SKY, C_NAVY, '#8C564B', '#64748B']
    fig, ax = plt.subplots(figsize=(8.8, 4.5))
    yt = np.arange(len(t_lbls))[::-1]
    ax.barh(yt, t_cnts, color=t_cols[:len(t_cnts)], height=0.68, edgecolor='white')
    for yi, c in zip(yt, t_cnts):
        ax.text(c + 5, yi, f'{c} ({100*c/682:.1f}%)', va='center', fontsize=8.4, color=C_NAVY, fontweight='bold' if c >= 60 else 'normal')
    ax.set_yticks(yt); ax.set_yticklabels(t_lbls)
    ax.set_xlim(0, 405)
    ax.set_xlabel('Failing or rejected API slots (total n = 682; 1,347 extracted − 665 full pass)')
    ax.set_title('Bug Taxonomy Across All 682 Failing/Rejected API Slots (0 Unresolved Exceptions)', loc='left', pad=10)
    ax.text(0.0, -0.18, '*RCA cross-check resolves the 70 trapping slots into 57 overflow + 6 runtime misaligned accesses + 3 invalid pointers + 4 stack traps. 0 syscalls; 1 lb (Gemini_L2_R04).',
            transform=ax.transAxes, fontsize=7.6, color='#475569')
    ax.grid(axis='x', linestyle=':', alpha=0.5); ax.set_axisbelow(True)
    save(fig, '09_error_category_distribution')

    # 10. Single-Cycle Delay Model Summary
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(9.8, 4.0))
    f_names = [('A', 'Arith. (A)'), ('L', 'Loops (L)'), ('V', 'Vectors (V)'), ('P', 'Procs. (P)'), ('R', 'Remain. (R)')]
    by_f = defaultdict(list)
    for r in dm:
        by_f[r['family']].append(float(r['static_body_ns']))
    yf = np.arange(5)[::-1]
    for yi, (fk, fl) in zip(yf, f_names):
        vs = by_f[fk]
        ax1.plot([min(vs), max(vs)], [yi, yi], color='#CBD5E1', lw=4.5, solid_capstyle='round')
        ax1.scatter(vs, [yi]*len(vs), color=C_SKY, edgecolor=C_NAVY, s=38, zorder=3, label='Task ref.' if yi==4 else '')
        ax1.plot(sum(vs)/len(vs), yi, 'D', color=C_ORANGE, ms=7, zorder=4, label='Family mean' if yi==4 else '')
    ax1.set_yticks(yf); ax1.set_yticklabels([fl for _, fl in f_names])
    ax1.set_xlim(0, 32); ax1.set_xlabel('Static body latency (ns; 800 ps/instr.)')
    ax1.set_title('30 Reference Solutions by Family', loc='left', fontsize=10)
    ax1.legend(frameon=False, loc='lower right'); ax1.grid(axis='x', linestyle=':', alpha=0.5); ax1.set_axisbelow(True)

    d_lbls = [r['config'].replace('_', ' ') for r in ds]
    d_ns = [float(r['mean_static_ns']) for r in ds]
    yd = np.arange(len(d_lbls))[::-1]
    ax2.barh(yd, d_ns, color=[C_GRAY if 'GPT' in l else C_BLUE for l in d_lbls], height=0.65)
    for yi, v in zip(yd, d_ns):
        ax2.text(v + 0.3, yi, f'{v:.2f} ns', va='center', fontsize=8.0, color=C_NAVY)
    ax2.set_yticks(yd); ax2.set_yticklabels(d_lbls, fontsize=8.3)
    ax2.set_xlim(0, 24); ax2.set_xlabel('Mean static body latency (ns)')
    ax2.set_title('1,565 Full-Bank Passers by Condition', loc='left', fontsize=10)
    ax2.grid(axis='x', linestyle=':', alpha=0.5); ax2.set_axisbelow(True)
    save(fig, '10_delay_model_summary')


if __name__ == '__main__':
    main()
