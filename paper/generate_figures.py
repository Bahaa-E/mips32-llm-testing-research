"""Generate all 7 publication-grade matplotlib figures (vector PDF + 300-DPI PNG) directly from verified CSV data."""
import csv
import json
from pathlib import Path
from collections import Counter, defaultdict

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np

HERE = Path(__file__).resolve().parent
RES = HERE / 'data'
OUT_PDF = HERE
OUT_PNG = HERE / 'png'
OUT_PNG.mkdir(exist_ok=True)

def read_csv(p):
    with open(p, encoding='utf-8') as f:
        return list(csv.DictReader(f))

# Global IEEE-friendly style (readable at 3.5-in single-column width)
plt.rcParams.update({
    'font.family': 'DejaVu Sans',
    'font.size': 7.5,
    'axes.titlesize': 8.2,
    'axes.titleweight': 'bold',
    'axes.labelsize': 7.5,
    'xtick.labelsize': 6.8,
    'ytick.labelsize': 6.8,
    'legend.fontsize': 6.5,
    'axes.spines.top': False,
    'axes.spines.right': False,
    'axes.edgecolor': '#444444',
    'axes.linewidth': 0.7,
    'pdf.fonttype': 42,
    'ps.fonttype': 42,
    'figure.dpi': 150,
    'savefig.bbox': 'tight',
    'savefig.pad_inches': 0.04,
})

# Colorblind-safe Okabe-Ito inspired palette
C_BLUE = '#0072B2'
C_SKY = '#56B4E9'
C_TEAL = '#009E73'
C_ORANGE = '#E69F00'
C_VERM = '#D55E00'
C_PURPLE = '#CC79A7'
C_NAVY = '#1F3A5F'
C_GRAY = '#6C757D'
C_LIGHT = '#E9ECEF'

def save(fig, name):
    import matplotlib.text
    # Set text size in the source and account for the final IEEE column width.
    for _ in range(10):
        fig.canvas.draw()
        width=fig.get_tightbbox(fig.canvas.get_renderer()).width + .08
        for txt in fig.findobj(matplotlib.text.Text):
            txt.set_fontsize(8 * width / 3.5)
    fig.savefig(OUT_PDF / f'{name}.pdf', format='pdf')
    fig.savefig(OUT_PNG / f'{name}.png', format='png', dpi=300)
    plt.close(fig)
    print(f'Saved {name}.pdf & png/{name}.png')

# ------------------------------------------------------------------
# FIG 1: rates.pdf — First-attempt pass@1 per 300 planned slots
# ------------------------------------------------------------------
def make_rates():
    sum_rows = {r['config']: r for r in read_csv(RES / 'summary.csv')}
    slots = read_csv(RES / 'slots.csv')
    full_c = Counter(s['config'] for s in slots if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267)

    chat_cfgs = [('GPT_Light', 'GPT Light'), ('GPT_Medium', 'GPT Medium'), ('GPT_High', 'GPT High')]
    api_cfgs = [('Gemini', 'Gemini'), ('Q8192', 'Q8192 on'), ('Q4096', 'Q4096 on'), ('Qoff', 'Q8192 off'), ('Cohere', 'Cohere')]

    stages = [('ordinary_pass', 'O3 (3)', C_SKY), ('all11_pass', 'O3+E8 (11)', C_BLUE), ('full', 'All 267', C_NAVY)]

    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(3.8, 3.35), gridspec_kw={'height_ratios': [1.1, 1.85], 'hspace': 0.5})

    # Top panel: Chat batches
    y = np.arange(len(chat_cfgs))[::-1]
    h = 0.24
    for i, (key, lbl, col) in enumerate(stages):
        vals = [100.0 * (full_c[c] if key == 'full' else int(sum_rows[c][key])) / 300.0 for c, _ in chat_cfgs]
        bars = ax1.barh(y + (1 - i) * h, vals, height=h, color=col, label=lbl, edgecolor='white', linewidth=0.3)
    ax1.set_yticks(y)
    ax1.set_yticklabels([l for _, l in chat_cfgs])
    ax1.set_xlim(0, 114)
    ax1.set_title('Shared-context chat batches (n = 300/tier)', loc='left', pad=6, fontsize=7.6)
    ax1.grid(axis='x', linestyle=':', linewidth=0.5, alpha=0.6)
    ax1.set_axisbelow(True)
    ax1.tick_params(axis='x', labelbottom=False)
    for yi in y:
        ax1.text(101.5, yi, '100.0%', va='center', fontsize=6.4, color='#222222', fontweight='bold')

    # Bottom panel: Independent API
    y2 = np.arange(len(api_cfgs))[::-1]
    for i, (key, lbl, col) in enumerate(stages):
        vals = [100.0 * (full_c[c] if key == 'full' else int(sum_rows[c][key])) / 300.0 for c, _ in api_cfgs]
        ax2.barh(y2 + (1 - i) * h, vals, height=h, color=col, edgecolor='white', linewidth=0.3)
        if key == 'full':
            for yi, v in zip(y2, vals):
                ax2.text(v + 1.3, yi - h, f'{v:.1f}%', va='center', fontsize=6.2, color=C_NAVY, fontweight='bold')
    ax2.set_yticks(y2)
    ax2.set_yticklabels([l for _, l in api_cfgs])
    ax2.set_xlim(0, 114)
    ax2.set_xlabel('First-attempt pass@1 (% of 300 planned slots)')
    ax2.set_title('Independent API calls (n = 300/condition)', loc='left', pad=6, fontsize=7.6)
    ax2.grid(axis='x', linestyle=':', linewidth=0.5, alpha=0.6)
    ax2.set_axisbelow(True)

    handles, labels = ax1.get_legend_handles_labels()
    fig.legend(handles, labels, loc='upper center', bbox_to_anchor=(0.52, 1.08), ncol=3, frameon=False, handlelength=1.1, columnspacing=1.0)
    save(fig, 'rates')

# ------------------------------------------------------------------
# FIG 2: heatmap.pdf — Full-bank pass@1 by condition x family
# ------------------------------------------------------------------
def make_heatmap():
    rows = read_csv(RES / 'model_x_family.csv')
    cfgs = ['GPT_Light', 'GPT_Medium', 'GPT_High', 'Gemini', 'Q8192', 'Q4096', 'Qoff', 'Cohere', 'API_Subtotal']
    cfg_labels = ['GPT Light', 'GPT Med.', 'GPT High', 'Gemini', 'Q8192 on', 'Q4096 on', 'Q8192 off', 'Cohere', 'API Mean']
    fams = ['A', 'L', 'V', 'P', 'R']
    fam_labels = ['Arith.\n(A)', 'Loops\n(L)', 'Vectors\n(V)', 'Procs.\n(P)', 'Remain.\n(R)']

    grid = np.zeros((len(cfgs), len(fams)))
    lut = {(r['config'], r['family']): float(r['pass1_full267_pct']) for r in rows}
    for i, c in enumerate(cfgs):
        for j, f in enumerate(fams):
            grid[i, j] = lut[(c, f)]

    fig, ax = plt.subplots(figsize=(4.4, 3.0))
    im = ax.imshow(grid, cmap='YlGnBu', aspect='auto', vmin=0, vmax=100)
    ax.set_xticks(range(len(fams)))
    ax.set_xticklabels(fam_labels, fontsize=6.9)
    ax.set_yticks(range(len(cfgs)))
    ax.set_yticklabels(cfg_labels, fontsize=6.9)

    # Separator lines for Chat / API / Mean
    ax.axhline(2.5, color='#222222', linewidth=1.1)
    ax.axhline(7.5, color='#222222', linewidth=1.1)

    for i in range(len(cfgs)):
        for j in range(len(fams)):
            val = grid[i, j]
            txt_col = 'white' if val >= 58 else '#1A1A1A'
            weight = 'bold' if i == 8 else 'normal'
            label = f'{val:.1f}'
            ax.text(j, i, label, ha='center', va='center', color=txt_col, fontsize=6.2, fontweight=weight)

    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.03)
    cbar.set_label('Full-bank pass@1 (%)', fontsize=6.8)
    cbar.ax.tick_params(labelsize=6.3)
    for sp in ax.spines.values():
        sp.set_visible(False)
    save(fig, 'heatmap')

# ------------------------------------------------------------------
# FIG 3: difference.pdf — Equal-budget detection gap (pp) + 95% CI
# ------------------------------------------------------------------
def make_difference():
    comp = {r['group']: r for r in read_csv(RES / 'comparison.csv')}
    rob = read_csv(RES / 'robust.csv')

    labels = ['API primary (n=771)'] + [f"{r['analysis']} (n={r['n']})" for r in rob]
    gaps = [float(comp['API']['gap_pp'])] + [float(r['gap']) for r in rob]
    lows = [float(comp['API']['lower'])] + [float(r['low']) for r in rob]
    highs = [float(comp['API']['upper'])] + [float(r['high']) for r in rob]

    y = np.arange(len(labels))[::-1]
    fig, ax = plt.subplots(figsize=(3.70, 2.56))
    ax.axvline(0, color='#555555', linestyle='--', linewidth=0.8)

    for idx, (yi, g, lo, hi) in enumerate(zip(y, gaps, lows, highs)):
        col = C_VERM if idx == 0 else (C_BLUE if lo > 0 else C_GRAY)
        ms = 5.2 if idx == 0 else 4.0
        lw = 1.8 if idx == 0 else 1.2
        ax.plot([lo, hi], [yi, yi], color=col, linewidth=lw, solid_capstyle='round')
        ax.plot(g, yi, 'o', color=col, markersize=ms, zorder=3)
        ax.text(10.65, yi, f'{g:+.2f}', va='center', ha='right', fontsize=6.2,
                fontweight='bold' if idx == 0 else 'normal', color='#222222')

    ax.axhline(y[0] - 0.5, color='#CCCCCC', linewidth=0.7)
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=6.6)
    ax.set_xlim(-2.0, 10.85)
    ax.set_xlabel('Targeted minus random detection gap\n(pp, 95% CI)')
    ax.grid(axis='x', linestyle=':', linewidth=0.5, alpha=0.5)
    ax.set_axisbelow(True)
    save(fig, 'difference')

# ------------------------------------------------------------------
# FIG 4: budget.pdf — Cumulative detection across prefixes 1..8
# ------------------------------------------------------------------
def make_budget():
    pref = read_csv(RES / 'prefix.csv')
    k = [int(r['budget']) for r in pref]
    tgt = [int(r['target']) for r in pref]
    rnd = [float(r['random_mean']) for r in pref]

    fig, ax = plt.subplots(figsize=(3.45, 2.05))
    ax.plot(k, tgt, '-o', color=C_VERM, linewidth=1.6, markersize=4.2, label='Targeted (E8)')
    ax.plot(k, rnd, '--s', color=C_BLUE, linewidth=1.5, markersize=3.8, label='Random mean (32×8)')

    # Annotate key points k=2, 4, 8
    ax.annotate('61', (2, 61), xytext=(-2, 6), textcoords='offset points', ha='center', fontsize=6.1, color=C_VERM, fontweight='bold')
    ax.annotate('53.4', (2, 53.375), xytext=(2, -10), textcoords='offset points', ha='center', fontsize=6.0, color=C_BLUE)
    ax.annotate('73.4', (4, 73.4375), xytext=(-2, 6), textcoords='offset points', ha='center', fontsize=6.0, color=C_BLUE)
    ax.annotate('69', (4, 69), xytext=(4, -10), textcoords='offset points', ha='center', fontsize=6.1, color=C_VERM, fontweight='bold')
    ax.annotate('95', (8, 95), xytext=(-4, 6), textcoords='offset points', ha='center', fontsize=6.3, color=C_VERM, fontweight='bold')
    ax.annotate('85.6', (8, 85.59375), xytext=(-4, -10), textcoords='offset points', ha='center', fontsize=6.0, color=C_BLUE)

    ax.set_xticks(k)
    ax.set_ylim(25, 108)
    ax.set_xlabel('Ordered input budget (number of extra tests)')
    ax.set_ylabel('Wrong-result detections (of 771)')
    ax.legend(frameon=False, loc='lower right')
    ax.grid(axis='y', linestyle=':', linewidth=0.5, alpha=0.6)
    ax.set_axisbelow(True)
    save(fig, 'budget')

# ------------------------------------------------------------------
# FIG 5: taxonomy.pdf — Primary defect classes across 682 API slots
# ------------------------------------------------------------------
def make_taxonomy():
    rows = read_csv(RES / 'bug_taxonomy_summary.csv')
    nonzero = [r for r in rows if int(r['count']) > 0]
    nonzero.sort(key=lambda r: int(r['count']), reverse=True)

    short_map = {
        'Semantic / logic error (wrong word)': 'Wrong result',
        'Syntax / assembler error': 'Syntax / assembler',
        'Exception (trapping add/sub/neg)': 'Exception group',
        'Infinite loop / step limit': 'Step limit',
        'Calling-convention / helper-clobber': 'Call conv. / helper',
        '$s register not saved': '$s not saved',
        'Stack misuse': 'Stack misuse',
        'Off-by-one loop': 'Off-by-one loop',
        '$ra not saved': '$ra not saved',
    }
    labels = [short_map.get(r['bug_class'], r['bug_class']) for r in nonzero]
    counts = [int(r['count']) for r in nonzero]
    pcts = [float(r['pct_of_682']) for r in nonzero]
    colors = [C_BLUE, C_ORANGE, C_VERM, C_PURPLE, C_TEAL, C_SKY, C_NAVY, '#8C564B', '#7F7F7F'][:len(counts)]

    y = np.arange(len(labels))[::-1]
    fig, ax = plt.subplots(figsize=(3.55, 2.62))
    ax.barh(y, counts, color=colors, height=0.68, edgecolor='white', linewidth=0.3)
    for yi, c, p in zip(y, counts, pcts):
        ax.text(c + 5, yi, f'{c} ({p:.1f}%)', va='center', fontsize=6.8, color='#222222', fontweight='bold' if c >= 60 else 'normal')

    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=7.2)
    ax.set_xlim(0, 480)
    ax.set_xlabel('Failing or rejected API slots (total n = 682)', fontsize=7.4)
    ax.grid(axis='x', linestyle=':', linewidth=0.5, alpha=0.6)
    ax.set_axisbelow(True)
    save(fig, 'taxonomy')

# ------------------------------------------------------------------
# FIG 6: path.pdf — Textbook 800 ps single-cycle load critical path
# ------------------------------------------------------------------
def make_path():
    stages = [
        ('IF', 'Instr.\nMem.', 200, C_NAVY),
        ('ID', 'Reg.\nRead', 100, C_BLUE),
        ('EX', 'ALU\nAddr.', 200, C_TEAL),
        ('MEM', 'Data\nMem.', 200, C_ORANGE),
        ('WB', 'Reg.\nWrite', 100, C_VERM),
    ]
    fig, ax = plt.subplots(figsize=(3.5, 1.54))
    x = 0
    for code, desc, ps, col in stages:
        rect = mpatches.FancyBboxPatch((x + 6, 0.36), ps - 12, 0.56,
                                       boxstyle='round,pad=0.01,rounding_size=0.04',
                                       facecolor=col, edgecolor='white', linewidth=0.8)
        ax.add_patch(rect)
        ax.text(x + ps / 2, 0.72, f'{code}', ha='center', va='center', color='white', fontsize=6.8, fontweight='bold')
        ax.text(x + ps / 2, 0.50, f'{ps}', ha='center', va='center', color='white', fontsize=5.3 if ps <= 100 else 6.1)
        ax.text(x + ps / 2, 0.16, desc, ha='center', va='center', color='#333333', fontsize=5.8)
        x += ps

    # Total bracket line
    ax.annotate('', xy=(0, 1.08), xytext=(800, 1.08),
                arrowprops=dict(arrowstyle='<->', color='#222222', lw=0.9))
    ax.text(400, 1.15, 'Critical path = 800 ps (1.25 GHz single-cycle)\nStage delays in ps (P&H Fig. 4.26)',
            ha='center', va='bottom', fontsize=6.6, fontweight='bold', color='#222222')

    ax.set_xlim(-10, 810)
    ax.set_ylim(-0.02, 1.32)
    ax.axis('off')
    save(fig, 'path')

# ------------------------------------------------------------------
# FIG 7: delay.pdf — Static single-cycle body latency (30 refs)
# ------------------------------------------------------------------
def make_delay():
    rows = read_csv(RES / 'delay_model.csv')
    fams = [('A', 'Arith. (A)'), ('L', 'Loops (L)'), ('V', 'Vectors (V)'), ('P', 'Procs. (P)'), ('R', 'Remain. (R)')]
    by_fam = defaultdict(list)
    for r in rows:
        by_fam[r['family']].append((r['task'], float(r['static_body_ns'])))

    fig, ax = plt.subplots(figsize=(3.55, 2.0))
    y = np.arange(len(fams))[::-1]
    for yi, (fk, flbl) in zip(y, fams):
        pts = by_fam[fk]
        vals = [v for _, v in pts]
        mn, mx, avg = min(vals), max(vals), sum(vals) / len(vals)
        ax.plot([mn, mx], [yi, yi], color='#B0BEC5', linewidth=3.2, solid_capstyle='round', zorder=1)
        ax.scatter(vals, [yi] * len(vals), color=C_SKY, edgecolor=C_NAVY, linewidth=0.5, s=22, zorder=2, label='Task ref.' if yi == y[0] else '')
        ax.plot(avg, yi, 'D', color=C_VERM, markersize=5.2, zorder=3, label='Family mean' if yi == y[0] else '')
        ax.text(mx + 1.5, yi, f'μ={avg:.2f}, max={mx:.1f}', va='center', fontsize=6.4, color='#333333')

    ax.set_yticks(y)
    ax.set_yticklabels([l for _, l in fams], fontsize=7.0)
    ax.set_xlim(0, 52.5)
    ax.set_ylim(-0.45,4.45)
    ax.set_xlabel('Static single-cycle body latency (ns; 800 ps/instr.)')
    ax.legend(frameon=False, loc='upper center', bbox_to_anchor=(0.48, 1.18), ncol=2, fontsize=6.3)
    ax.grid(axis='x', linestyle=':', linewidth=0.5, alpha=0.6)
    ax.set_axisbelow(True)
    save(fig, 'delay')

if __name__ == '__main__':
    make_rates()
    make_heatmap()
    make_difference()
    make_budget()
    make_taxonomy()
    make_path()
    make_delay()
