"""Build accessible 10-minute (10-slide, ~1,400-word notes, >=18 pt body, >=14 pt chart labels) ECE342 Project 5 deck."""
import csv
import tempfile
from collections import defaultdict
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import numpy as np
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Inches, Pt

HERE = Path(__file__).resolve().parent
OUT_DIR = HERE.parent
RES = HERE / 'results'
OUT_PPTX = OUT_DIR / 'MIPS_Presentation.pptx'

# Palette (matches IEEE paper colorblind-safe palette)
NAVY   = RGBColor(0x1F, 0x3A, 0x5F)
BLUE   = RGBColor(0x00, 0x72, 0xB2)
VERM   = RGBColor(0xD5, 0x5E, 0x00)
TEAL   = RGBColor(0x00, 0x9E, 0x73)
BG     = RGBColor(0xFF, 0xFF, 0xFF)
CARD   = RGBColor(0xF4, 0xF6, 0xF9)
BORDER = RGBColor(0xD0, 0xD7, 0xDE)
DARK   = RGBColor(0x1A, 0x20, 0x2C)
MUTED  = RGBColor(0x4A, 0x55, 0x68)
WHITE  = RGBColor(0xFF, 0xFF, 0xFF)

C_NAVY   = '#1F3A5F'
C_BLUE   = '#0072B2'
C_SKY    = '#56B4E9'
C_TEAL   = '#009E73'
C_ORANGE = '#E69F00'
C_VERM   = '#D55E00'
C_PURPLE = '#7A4FBF'

FONT = 'Calibri'


def rcsv(name):
    with open(RES / f'{name}.csv', encoding='utf-8') as f:
        return list(csv.DictReader(f))


# ------------------------------------------------------------------
# Large-label slide charts (rendered at exact slide inches so >=14 pt visually)
# ------------------------------------------------------------------
def make_slide_charts(cdir: Path):
    plt.rcParams.update({'font.family': 'DejaVu Sans', 'axes.edgecolor': '#334155', 'axes.linewidth': 1.0})

    # 1. pass@1 horizontal bars (5.8 x 4.4 in -> placed at width 5.85 in => 1:1 pt size!)
    sum_rows = {r['config']: r for r in rcsv('summary')}
    slots = rcsv('slots')
    full_pass = defaultdict(int)
    for s in slots:
        if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267:
            full_pass[s['config']] += 1
    cfgs = [
        ('Cohere', 'Cohere'),
        ('Qoff', 'Q8192 off'),
        ('Q4096', 'Q4096 on'),
        ('Q8192', 'Q8192 on'),
        ('Gemini', 'Gemini'),
        ('GPT_Light', 'GPT L/M/H*'),
    ]
    labels = [lbl for _, lbl in cfgs]
    o3 = [100 * int(sum_rows[k]['ordinary_pass']) / 300 for k, _ in cfgs]
    o3e8 = [100 * int(sum_rows[k]['all11_pass']) / 300 for k, _ in cfgs]
    all267 = [100 * full_pass[k] / 300 for k, _ in cfgs]

    fig, ax = plt.subplots(figsize=(6.0, 4.3))
    y = np.arange(len(labels))
    h = 0.26
    ax.barh(y + h, o3, h, color=C_SKY, label='O3 (3)')
    ax.barh(y, o3e8, h, color=C_BLUE, label='O3+E8 (11)')
    ax.barh(y - h, all267, h, color=C_NAVY, label='All 267')
    for yi, v in zip(y, all267):
        ax.text(v + 1.5, yi - h, f'{v:.1f}%', va='center', fontsize=14, fontweight='bold', color=C_NAVY)
    ax.set_yticks(y)
    ax.set_yticklabels(labels, fontsize=14, fontweight='bold')
    ax.set_xlim(0, 118)
    ax.set_xlabel('First-attempt pass@1 (% of 300)', fontsize=14)
    ax.tick_params(axis='x', labelsize=14)
    ax.legend(loc='lower right', fontsize=13.5, frameon=True, facecolor='white')
    ax.axhline(4.5, color='#94A3B8', linestyle='--', linewidth=1.2)
    ax.grid(axis='x', linestyle=':', alpha=0.5)
    ax.set_axisbelow(True)
    ax.spines['top'].set_visible(False)
    ax.spines['right'].set_visible(False)
    fig.tight_layout()
    fig.savefig(cdir / 'rates.png', dpi=200)
    plt.close(fig)

    # 2. Equal-budget prefix line chart (5.9 x 3.85 in)
    pref = rcsv('prefix')
    bx = [int(r['budget']) for r in pref]
    ty = [int(r['target']) for r in pref]
    ry = [float(r['random_mean']) for r in pref]
    fig, ax = plt.subplots(figsize=(5.9, 3.8))
    ax.plot(bx, ty, '-o', color=C_VERM, linewidth=3.2, markersize=9, label='Targeted (E8)')
    ax.plot(bx, ry, '--s', color=C_BLUE, linewidth=3.0, markersize=8, label='Random mean (32×8)')
    ax.text(8.05, ty[-1] + 2.5, '95', fontsize=15, fontweight='bold', color=C_VERM, ha='right')
    ax.text(8.05, ry[-1] - 7.5, '85.6', fontsize=15, fontweight='bold', color=C_BLUE, ha='right')
    ax.set_xticks(bx)
    ax.set_xlabel('Extra input budget (tests)', fontsize=14.5)
    ax.set_ylabel('Wrong-word hits (/ 771)', fontsize=14.5)
    ax.set_ylim(28, 108)
    ax.tick_params(labelsize=14)
    ax.legend(loc='upper left', fontsize=14, frameon=False)
    ax.grid(True, linestyle=':', alpha=0.5)
    ax.spines['top'].set_visible(False)
    ax.spines['right'].set_visible(False)
    fig.tight_layout()
    fig.savefig(cdir / 'budget.png', dpi=200)
    plt.close(fig)

    # 3. Bootstrap CI forest plot (5.9 x 3.8 in)
    rob = rcsv('robust')
    comp = {r['group']: r for r in rcsv('comparison')}['API']
    ci_rows = [('API primary', float(comp['gap_pp']), float(comp['lower']), float(comp['upper']), True)]
    short_names = {
        'Variable O3': 'Variable O3',
        'Constant O3': 'Constant O3',
        'Task equal': 'Task equal',
        'Config equal': 'Config equal',
        'Disjoint groups': 'Disjoint grp.',
        'Deduplicated': 'Deduplicated',
        'Any failure': 'Any failure',
    }
    for r in rob:
        ci_rows.append((short_names.get(r['analysis'], r['analysis']), float(r['gap']), float(r['low']), float(r['high']), False))
    fig, ax = plt.subplots(figsize=(5.9, 3.8))
    yy = np.arange(len(ci_rows))[::-1]
    ax.axvline(0, color='#334155', linestyle='--', linewidth=1.6)
    for yi, (lbl, g, lo, hi, prim) in zip(yy, ci_rows):
        col = C_VERM if prim else (C_BLUE if lo > 0 else '#64748B')
        ax.plot([lo, hi], [yi, yi], color=col, linewidth=3.4 if prim else 2.5, solid_capstyle='round')
        ax.plot(g, yi, 'o', color=col, markersize=9 if prim else 7)
    ax.set_yticks(yy)
    ax.set_yticklabels([r[0] for r in ci_rows], fontsize=13.5, fontweight='bold')
    ax.set_xlim(-2.2, 7.6)
    ax.set_xlabel('Gap: targeted − random (pp, 95% CI)', fontsize=14)
    ax.tick_params(axis='x', labelsize=14)
    ax.grid(axis='x', linestyle=':', alpha=0.5)
    ax.spines['top'].set_visible(False)
    ax.spines['right'].set_visible(False)
    fig.tight_layout()
    fig.savefig(cdir / 'difference.png', dpi=200)
    plt.close(fig)

    # 4. Bug taxonomy bar chart (6.5 x 4.4 in)
    tax = [r for r in rcsv('bug_taxonomy_summary') if int(r['count']) > 0]
    tax.sort(key=lambda r: int(r['count']), reverse=True)
    short_map = {
        'Semantic / logic error (wrong word)': 'Semantic / logic',
        'Syntax / assembler error': 'Syntax / assem.',
        'Exception (trapping add/sub/neg)': 'Trapping ops*',
        'Infinite loop / step limit': 'Infinite loop',
        'Calling-convention / helper-clobber': 'Call conv./helper',
        '$s register not saved': '$s not saved',
        'Stack misuse': 'Stack misuse',
        'Off-by-one loop': 'Off-by-one loop',
        '$ra not saved': '$ra not saved',
    }
    colors = [C_BLUE, C_ORANGE, C_VERM, C_PURPLE, C_TEAL, C_SKY, C_NAVY, '#8C564B', '#64748B']
    fig, ax = plt.subplots(figsize=(6.4, 4.35))
    yt = np.arange(len(tax))[::-1]
    cnts = [int(r['count']) for r in tax]
    ax.barh(yt, cnts, color=colors[:len(tax)], height=0.68)
    for yi, c in zip(yt, cnts):
        ax.text(c + 6, yi, str(c), va='center', fontsize=14, fontweight='bold', color='#1A202C')
    ax.set_yticks(yt)
    ax.set_yticklabels([short_map.get(r['bug_class'], r['bug_class']) for r in tax], fontsize=14)
    ax.set_xlim(0, 395)
    ax.set_xlabel('API slots (total n = 682)', fontsize=14)
    ax.tick_params(axis='x', labelsize=14)
    ax.grid(axis='x', linestyle=':', alpha=0.5)
    ax.set_axisbelow(True)
    ax.spines['top'].set_visible(False)
    ax.spines['right'].set_visible(False)
    fig.tight_layout()
    fig.savefig(cdir / 'taxonomy.png', dpi=200)
    plt.close(fig)

    # 5. Delay range chart + critical path (6.0 x 3.2 in + 6.0 x 1.7 in)
    dm = rcsv('delay_model')
    fams = [('A', 'Arith.'), ('L', 'Loops'), ('V', 'Vectors'), ('P', 'Procs.'), ('R', 'Remain.')]
    by_f = defaultdict(list)
    for r in dm:
        by_f[r['family']].append(float(r['static_body_ns']))
    fig, ax = plt.subplots(figsize=(6.0, 3.15))
    yd = np.arange(len(fams))[::-1]
    for yi, (fk, flbl) in zip(yd, fams):
        vals = by_f[fk]
        mn, mx, avg = min(vals), max(vals), sum(vals) / len(vals)
        ax.plot([mn, mx], [yi, yi], color='#CBD5E1', linewidth=6, solid_capstyle='round', zorder=1)
        ax.scatter(vals, [yi] * len(vals), color=C_SKY, edgecolor=C_NAVY, linewidth=1.0, s=70, zorder=2)
        ax.plot(avg, yi, 'D', color=C_VERM, markersize=10, zorder=3)
        ax.text(mx + 1.1, yi, f'{avg:.1f} ns', va='center', fontsize=14, fontweight='bold', color='#1A202C')
    ax.set_yticks(yd)
    ax.set_yticklabels([l for _, l in fams], fontsize=14.5, fontweight='bold')
    ax.set_xlim(0, 38)
    ax.set_xlabel('Static latency (ns; 800 ps / instr.)', fontsize=14)
    ax.tick_params(axis='x', labelsize=14)
    ax.grid(axis='x', linestyle=':', alpha=0.5)
    ax.set_axisbelow(True)
    ax.spines['top'].set_visible(False)
    ax.spines['right'].set_visible(False)
    fig.tight_layout()
    fig.savefig(cdir / 'delay.png', dpi=200)
    plt.close(fig)

    fig, ax = plt.subplots(figsize=(6.0, 1.55))
    x = 0
    for code, ps, col in [('IF', 200, C_NAVY), ('ID', 100, C_BLUE), ('EX', 200, C_TEAL), ('MEM', 200, C_ORANGE), ('WB', 100, C_VERM)]:
        rect = mpatches.FancyBboxPatch((x + 6, 0.18), ps - 12, 0.56,
                                       boxstyle='round,pad=0.01,rounding_size=0.04',
                                       facecolor=col, edgecolor='white', linewidth=1.2)
        ax.add_patch(rect)
        ax.text(x + ps / 2, 0.53, code, ha='center', va='center', color='white', fontsize=15, fontweight='bold')
        ax.text(x + ps / 2, 0.30, f'{ps}', ha='center', va='center', color='white', fontsize=13)
        x += ps
    ax.text(400, 0.90, '800 ps Critical Path (1.25 GHz, P&H Fig. 4.26)', ha='center', va='bottom', fontsize=14.5, fontweight='bold', color=C_NAVY)
    ax.set_xlim(-10, 810)
    ax.set_ylim(0.05, 1.12)
    ax.axis('off')
    fig.tight_layout(pad=0.2)
    fig.savefig(cdir / 'path.png', dpi=200)
    plt.close(fig)


# ------------------------------------------------------------------
# Presentation helpers (strict >=18 pt body text!)
# ------------------------------------------------------------------
def set_bg(slide, color=BG):
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = color


def add_bar(slide, x, y, w, h, color):
    sh = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    sh.fill.solid()
    sh.fill.fore_color.rgb = color
    sh.line.fill.background()
    return sh


def add_card(slide, x, y, w, h, fill=CARD, border=BORDER):
    sh = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    sh.adjustments[0] = 0.04
    sh.fill.solid()
    sh.fill.fore_color.rgb = fill
    sh.line.color.rgb = border
    sh.line.width = Pt(1.2)
    return sh


def add_text(slide, x, y, w, h, text, size=18, bold=False, italic=False, color=DARK, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    tf.margin_left = Pt(2)
    tf.margin_right = Pt(2)
    tf.margin_top = Pt(2)
    tf.margin_bottom = Pt(2)
    p = tf.paragraphs[0]
    p.alignment = align
    r = p.add_run()
    r.text = text
    r.font.name = FONT
    r.font.size = Pt(size)
    r.font.bold = bold
    r.font.italic = italic
    r.font.color.rgb = color
    return tb


def add_bullets(slide, x, y, w, h, items, size=18, space_after=12, color=DARK):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = Pt(4)
    tf.margin_right = Pt(4)
    for i, item in enumerate(items):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.space_after = Pt(space_after)
        if isinstance(item, tuple):
            lead, body = item
            r1 = p.add_run()
            r1.text = f'•  {lead} '
            r1.font.name = FONT
            r1.font.size = Pt(size)
            r1.font.bold = True
            r1.font.color.rgb = NAVY
            r2 = p.add_run()
            r2.text = body
            r2.font.name = FONT
            r2.font.size = Pt(size)
            r2.font.color.rgb = color
        else:
            r = p.add_run()
            r.text = f'•  {item}'
            r.font.name = FONT
            r.font.size = Pt(size)
            r.font.color.rgb = color
    return tb


def add_header(slide, kicker, title, slide_num):
    set_bg(slide, BG)
    add_bar(slide, 0, 0, 13.333, 0.14, NAVY)
    add_text(slide, 0.65, 0.25, 10.2, 0.36, kicker.upper(), size=14, bold=True, color=BLUE)
    add_text(slide, 0.65, 0.58, 12.0, 0.65, title, size=28, bold=True, color=NAVY)
    add_bar(slide, 0.65, 1.28, 12.03, 0.03, BORDER)
    add_text(slide, 0.65, 6.96, 9.5, 0.38, 'ECE342 Computer Organization  ·  Nile University  ·  Fall 2026', size=14, color=MUTED)
    add_text(slide, 11.7, 6.96, 0.98, 0.38, f'{slide_num} / 10', size=14, bold=True, color=NAVY, align=PP_ALIGN.RIGHT)


def add_kpi(slide, x, y, w, h, val, label, accent=BLUE):
    add_card(slide, x, y, w, h)
    add_bar(slide, x, y, 0.10, h, accent)
    add_text(slide, x + 0.24, y + 0.14, w - 0.32, 0.62, val, size=30, bold=True, color=accent)
    add_text(slide, x + 0.24, y + 0.78, w - 0.32, 0.42, label, size=18, bold=True, color=DARK)


def add_table(slide, x, y, w, h, headers, rows, col_widths=None, font_size=18):
    shape = slide.shapes.add_table(len(rows) + 1, len(headers), Inches(x), Inches(y), Inches(w), Inches(h))
    tbl = shape.table
    if col_widths:
        for i, cw in enumerate(col_widths):
            tbl.columns[i].width = Inches(cw)
    for c, htxt in enumerate(headers):
        cell = tbl.cell(0, c)
        cell.fill.solid()
        cell.fill.fore_color.rgb = NAVY
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = cell.text_frame.paragraphs[0]
        p.alignment = PP_ALIGN.LEFT if c == 0 else PP_ALIGN.CENTER
        r = p.add_run()
        r.text = htxt
        r.font.name = FONT
        r.font.size = Pt(font_size)
        r.font.bold = True
        r.font.color.rgb = WHITE
    for ri, row in enumerate(rows, 1):
        bg = CARD if ri % 2 == 0 else WHITE
        for c, val in enumerate(row):
            cell = tbl.cell(ri, c)
            cell.fill.solid()
            cell.fill.fore_color.rgb = bg
            cell.vertical_anchor = MSO_ANCHOR.MIDDLE
            p = cell.text_frame.paragraphs[0]
            p.alignment = PP_ALIGN.LEFT if c == 0 else PP_ALIGN.CENTER
            r = p.add_run()
            r.text = str(val)
            r.font.name = FONT
            r.font.size = Pt(font_size)
            r.font.bold = (c == 0)
            r.font.color.rgb = DARK
    return tbl


def add_notes(slide, timing, text):
    slide.notes_slide.notes_text_frame.text = f'[Timing: {timing}]\n\n{text}'


def build():
    with tempfile.TemporaryDirectory() as tmp:
        cdir = Path(tmp)
        make_slide_charts(cdir)

        prs = Presentation()
        prs.slide_width = Inches(13.333)
        prs.slide_height = Inches(7.5)
        BLANK = prs.slide_layouts[6]

        # ----------------------------------------------------------
        # SLIDE 1 — 0:45 (45s) — Title & Problem (~105 note words)
        # ----------------------------------------------------------
        s1 = prs.slides.add_slide(BLANK)
        set_bg(s1, NAVY)
        add_bar(s1, 0, 0, 0.24, 7.5, VERM)
        add_text(s1, 0.85, 1.15, 11.4, 0.45, 'ECE342 COMPUTER ORGANIZATION  ·  PROJECT 5  ·  FALL 2026', size=16, bold=True, color=RGBColor(0xA3, 0xC4, 0xDC))
        add_text(s1, 0.85, 1.80, 11.6, 2.15, 'Beyond Basic Testing:\nHow Correct Is LLM-Generated\nMIPS32 Assembly?', size=44, bold=True, color=WHITE)
        add_bar(s1, 0.85, 4.18, 3.2, 0.07, VERM)
        add_text(s1, 0.85, 4.48, 10.9, 1.05,
                 'Passing three ordinary examples is not correctness.\n'
                 'One digit counter failed at zero; another failed all 32 random groups.',
                 size=22, italic=True, color=RGBColor(0xE2, 0xE8, 0xF0))
        add_text(s1, 0.85, 5.85, 11.4, 0.90,
                 'Bahaa Eldin Mohamed  ·  Mazen Mohammed  ·  Hazem Ayman\n'
                 'Ahmed Essam  ·  Mohamed Tarek   |   Nile University   |   Dr. Salma Moustafa',
                 size=18, color=RGBColor(0xCB, 0xD5, 0xE1))
        add_notes(
            s1, '0:00–0:45 (45 seconds)',
            'Good morning everyone. Today our five-member Computer Engineering team presents our ECE342 Project 5 study: Beyond Basic Testing — Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code. '
            'Our motivation starts with a concrete grading trap. A model-generated MIPS32 digit counter passed all three ordinary classroom examples, yet returned zero instead of one when tested at input zero — an edge case missed by all 256 random inputs. Conversely, a second procedure passed every targeted boundary case, yet failed in every random group because it forgot to reset its run counter. '
            'Over the next ten minutes, we walk through our 2,400-slot evaluation, our 682-slot bug taxonomy, our cross-simulator check between MARS 4.5 and QtSpim 9.1.24, our single-cycle delay analysis, and honest deviations from the course brief.'
        )

        # ----------------------------------------------------------
        # SLIDE 2 — 1:00 (60s) — Benchmark & Models (~140 note words)
        # ----------------------------------------------------------
        s2 = prs.slides.add_slide(BLANK)
        add_header(s2, 'Benchmark & Models', '30 MIPS32 Tasks × 4 Model Families × 2,400 Slots', 2)
        add_kpi(s2, 0.65, 1.55, 2.82, 1.38, '30', 'Tasks (5 families)', BLUE)
        add_kpi(s2, 3.72, 1.55, 2.82, 1.38, '8', 'Conditions', TEAL)
        add_kpi(s2, 6.79, 1.55, 2.82, 1.38, '2,400', 'Planned Slots', NAVY)
        add_kpi(s2, 9.86, 1.55, 2.82, 1.38, '2,398', 'Returned Data', VERM)
        add_table(
            s2, 0.65, 3.28, 12.03, 3.10,
            ['Condition', 'Track / Weights', 'License', 'Cap'],
            [
                ['GPT-6.3 (L / M / H)', 'Commercial chat UI (3×300)', 'Proprietary', 'UI'],
                ['Gemini 3.1 Flash Lite', 'Commercial API (300)', 'Proprietary', '4k'],
                ['Cohere Command A', 'Open-weight API (300)', 'CC-BY-NC 4.0', '4k'],
                ['Qwen4 Thinking 4k / 8k', 'Open-weight API (2×300)', 'Apache 2.0', '4k / 8k'],
                ['Qwen4 No Thinking 8k', 'Open-weight API (300)', 'Apache 2.0', '8k'],
            ],
            col_widths=[3.65, 4.18, 2.40, 1.80], font_size=18
        )
        add_notes(
            s2, '0:45–1:45 (60 seconds)',
            'To move beyond toy tests, we built 30 standalone MIPS32 procedure contracts named probe across five content families of six tasks each: Arithmetic, Loops, Vectors, Procedures, and Remaining. Every prompt gives detailed register, calling-convention, and no-syscall requirements, and asks for both QtSpim- and MARS-compatible assembly. '
            'We evaluated eight configurations across four model families — two commercial closed-weight models and two open-weight models accessed through hosted APIs — with ten first-attempt samples per task, totaling 2,400 planned slots. Crucially, we keep the two collection tracks strictly separate. The 900 GPT-6.3 slots came from shared-context chat UI batches collected December 15–16, lacking snapshot IDs, seeds, and transcripts, with 276 duplicate hashes — 30.7 percent. The 1,500 independent API calls ran December 17–18 UTC at temperature 0.2 and top-p 0.95. Two Q4096 requests timed out ambiguously, leaving 2,398 returned responses; our earlier 450-slot pilot is excluded in full.'
        )

        # ----------------------------------------------------------
        # SLIDE 3 — 1:00 (60s) — Method (~145 note words)
        # ----------------------------------------------------------
        s3 = prs.slides.add_slide(BLANK)
        add_header(s3, 'Evaluation Method', 'Frozen Test Bank, 3-Bit ABI Mask, and Equal Budget', 3)
        add_card(s3, 0.65, 1.58, 5.82, 4.95)
        add_text(s3, 0.95, 1.85, 5.2, 0.45, 'Execution Harness', size=22, bold=True, color=NAVY)
        add_bullets(s3, 0.95, 2.48, 5.2, 3.8, [
            ('MARS 4.5 primary:', '8,192-step limit, 8,010 reference positions.'),
            ('267 cases / task:', 'O3 (ordinary), E8 (targeted), R256 (32×8 random).'),
            ('3-bit state mask:', 'ABI registers, read-only arrays, helper count.'),
            ('QtSpim 9.1.24:', 'O3 across 1,347 API slots + 30 controls.'),
        ], size=19, space_after=20)
        add_card(s3, 6.86, 1.58, 5.82, 4.95)
        add_text(s3, 7.16, 1.85, 5.2, 0.45, 'Equal-Budget Metric', size=22, bold=True, color=NAVY)
        add_card(s3, 7.16, 2.50, 5.22, 1.25, fill=WHITE, border=BLUE)
        add_text(s3, 7.26, 2.60, 5.02, 1.05,
                 'D = (100/n) · Σ [ E(i) − (1/32)·Σ R(i,g) ]\nTargeted minus random hits (pp)',
                 size=18, bold=True, color=NAVY, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
        add_bullets(s3, 7.16, 4.02, 5.2, 2.25, [
            ('pass@1:', 'Unbiased c / n over 300 planned slots.'),
            ('Paired API:', '771 clean-output O3 passers.'),
            ('Bootstrap:', '10,000 task-clustered draws (seed 342).'),
        ], size=19, space_after=16)
        add_notes(
            s3, '1:45–2:45 (60 seconds)',
            'Here is how our frozen evaluation pipeline enforces correctness beyond a single return word. Every extracted program is checked in MARS 4.5 with pseudo-instructions enabled, delayed branching disabled, and an 8,192-step limit against 267 inputs per task: three ordinary examples called O3, eight targeted boundary cases called E8, and 256 random inputs partitioned into 32 groups of eight called R256. All 30 reference solutions pass all 8,010 positions. '
            'Our wrapper computes a 3-bit state mask after each return: bit 1 verifies saved registers, frame pointer, global pointer, return address, and 8-byte stack alignment; bit 2 verifies read-only input arrays stayed untouched; bit 4 verifies exact helper call counts. To compare targeted and random testing fairly at an equal budget of eight extra inputs, Equation 1 computes D: the difference between each program’s E8 wrong-word flag and its average failure rate across the 32 random groups, over the 771 paired API ordinary passers returning clean numerical words.'
        )

        # ----------------------------------------------------------
        # SLIDE 4 — 1:00 (60s) — Pass@1 Results (~140 note words)
        # ----------------------------------------------------------
        s4 = prs.slides.add_slide(BLANK)
        add_header(s4, 'RQ1 · Pass@1 Results', 'API Full-Bank pass@1 Spans 22.3% to 78.0%', 4)
        s4.shapes.add_picture(str(cdir / 'rates.png'), Inches(0.65), Inches(1.52), width=Inches(6.25))
        add_card(s4, 7.22, 1.52, 5.46, 4.95)
        add_text(s4, 7.52, 1.80, 4.86, 0.45, 'Key RQ1 Findings', size=22, bold=True, color=NAVY)
        add_bullets(s4, 7.52, 2.42, 4.86, 3.85, [
            ('API attrition:', '871 O3 (58.1%) → 681 O3+E8 (45.4%) → 665 full (44.3%).'),
            ('Family range:', '34.7% (Loops) to 49.0% (Vectors / Remaining).'),
            ('Post-hoc tiers:', 'Easy 69.8% · Medium 40.0% · Hard 23.2%.'),
            ('Chat UI (*):', '900/900 passed (30.7% duplicates; separate track).'),
        ], size=19, space_after=18)
        add_notes(
            s4, '2:45–3:45 (60 seconds)',
            'Turning to research question one, Figure 1 shows first-attempt pass@1 across all 300 planned slots per condition. We plot GPT-6.3 chat batches separately above the dashed line because they reached 900 out of 900 passes under shared-context collection with no provenance metadata and 30.7 percent duplicate hashes. '
            'Among the 1,500 independent API calls, attrition is steep. Pass rate drops from 871 at O3 — 58.1 percent — down to 681 at O3 plus E8 — 45.4 percent — and 665 passing all 267 cases, or 44.3 percent. Full-bank API pass@1 spans from 22.3 percent for Cohere up to 78.0 percent for Gemini. Qwen4 8192 with thinking enabled scored 58.0 percent, compared to 40.0 percent at 4096 tokens and 23.3 percent with thinking off — though because token cap and mode varied across separate API runs, this cannot establish causality. Across post-hoc empirical tertile tiers, API pass@1 falls from 69.8 percent Easy to 23.2 percent Hard.'
        )

        # ----------------------------------------------------------
        # SLIDE 5 — 1:00 (60s) — Targeted vs Random (~145 note words)
        # ----------------------------------------------------------
        s5 = prs.slides.add_slide(BLANK)
        add_header(s5, 'RQ3 · Equal-Budget Testing', 'Targeted Leads Slightly (+1.22 pp), CI Crosses Zero', 5)
        s5.shapes.add_picture(str(cdir / 'difference.png'), Inches(0.60), Inches(1.50), width=Inches(5.95))
        s5.shapes.add_picture(str(cdir / 'budget.png'), Inches(6.78), Inches(1.50), width=Inches(5.95))
        add_kpi(s5, 0.65, 5.42, 2.84, 1.32, '95 vs 85.6', 'E8 vs Random', VERM)
        add_kpi(s5, 3.71, 5.42, 2.84, 1.32, '+1.22 pp', 'CI [−0.59, +3.14]', BLUE)
        add_kpi(s5, 6.77, 5.42, 2.84, 1.32, '190 / 871', 'O3→E8 Losses', NAVY)
        add_kpi(s5, 9.83, 5.42, 2.85, 1.32, '16', 'R256-Only Fails', TEAL)
        add_notes(
            s5, '3:45–4:45 (60 seconds)',
            'Now let us answer research question three: at an equal budget of eight extra inputs, does targeted testing beat random testing? Look carefully at both plots. On the right, targeted tests lead at budget two — 61 versus 53.4 — random pulls ahead at budget four — 73.4 versus 69 — and targeted leads again at budget eight with 95 detections, or 12.32 percent, versus 85.59 mean random detections, or 11.10 percent. '
            'The gap D is plus 1.22 percentage points. However, on the left, the 95 percent task-clustered bootstrap interval runs from minus 0.59 to plus 3.14 percentage points, crossing zero. Five of seven exploratory sensitivity checks also cross zero. Therefore, we explicitly do not claim statistical superiority. What is unambiguous practically is test strength: adding E8 exposed 190 of 871 ordinary API passers — 21.81 percent — including 96 wrong words, 76 exceptions, and 18 step limits, while random tests caught 16 more.'
        )

        # ----------------------------------------------------------
        # SLIDE 6 — 1:15 (75s) — Bug Taxonomy (~175 note words)
        # ----------------------------------------------------------
        s6 = prs.slides.add_slide(BLANK)
        add_header(s6, 'RQ2 · Bug Taxonomy', 'All 682 Failing / Rejected API Slots Classified', 6)
        s6.shapes.add_picture(str(cdir / 'taxonomy.png'), Inches(0.55), Inches(1.50), width=Inches(6.55))
        add_card(s6, 7.28, 1.52, 5.40, 5.00)
        add_text(s6, 7.56, 1.78, 4.86, 0.45, 'Verified Real Examples', size=22, bold=True, color=NAVY)
        add_bullets(s6, 7.56, 2.38, 4.86, 4.0, [
            ('Syntax:', 'Q4096_L1_R06 uses RISC-V srli.'),
            ('Trapping*:', 'Cohere_A1_R01 add; L3_R08 neg.'),
            ('Loop / $s / $ra:', 'L3_R10 no mflo; P4_R01; R2_R09.'),
            ('Stack / OOB:', 'V5_R04 overwrite; V6_R03 OOB.'),
            ('0-slot classes:', '0 syscalls; 6 rt. misaligned*; 1 lb.'),
        ], size=18.5, space_after=15)
        add_notes(
            s6, '4:45–6:00 (75 seconds)',
            'The centerpiece of Project 5 is our exhaustive bug taxonomy covering every single one of the 682 failing or rejected extracted API slots — that is 1,347 extracted minus 665 full-bank passers. Zero runtime exceptions remain unresolved; 29 slots were manually audited line by line, and 311 slots carry secondary multi-label tags. '
            'Semantic logic errors dominate at 330 slots, or 48.4 percent, followed by 107 syntax and assembler rejections at 15.7 percent, including Q4096_L1_R06 emitting RISC-V srli instead of srl. Next come 70 trapping add, sub, and neg candidates — resolved via root-cause cross-check into 57 arithmetic overflows like Cohere_A1_R01 and Cohere_L3_R08, 6 runtime misaligned word accesses like Cohere_V1_R06 computing 3 times a1 instead of 4 times a1 minus 1, 3 invalid pointers, and 4 stack traps. '
            'We also record 63 infinite loops, 61 helper or calling-convention clobbers, 37 unsaved $s registers, 7 stack misuse cases including frame self-overwrite in Qoff_V5_R04, 6 off-by-one loops, and 1 unsaved $ra in Qoff_R2_R09. Wrong syscall is zero because prompts forbade syscalls; only one byte load — lb in Gemini_L2_R04 — appeared.'
        )

        # ----------------------------------------------------------
        # SLIDE 7 — 1:00 (60s) — QtSpim vs MARS (~145 note words)
        # ----------------------------------------------------------
        s7 = prs.slides.add_slide(BLANK)
        add_header(s7, 'RQ2 · Cross-Simulator Check', '99.39% Match Hides 46 Parse Asymmetries & 7 Diffs', 7)
        add_kpi(s7, 0.65, 1.55, 2.84, 1.38, '1,137 / 1,144', 'Exact Matches', TEAL)
        add_kpi(s7, 3.71, 1.55, 2.84, 1.38, '46', 'Parse Asym.', VERM)
        add_kpi(s7, 6.77, 1.55, 2.84, 1.38, '7', 'Value Diffs', BLUE)
        add_kpi(s7, 9.83, 1.55, 2.85, 1.38, '203', 'Uncompared', NAVY)
        add_card(s7, 0.65, 3.28, 12.03, 3.25)
        add_text(s7, 0.95, 3.55, 11.4, 0.45, 'Two Simulators Can Agree on the Same Wrong Answer', size=22, bold=True, color=NAVY)
        add_bullets(s7, 0.95, 4.18, 11.4, 2.15, [
            ('Shared failures:', '294 of the 1,137 exact matches were both simulators agreeing on a failure.'),
            ('7 value diffs (6 programs):', '5 OOB array reads (e.g., Cohere_V6_R03: 17 vs 21) + 1 uninit lb (Gemini_L2_R04: 0 vs 56).'),
            ('Parse & runtime gaps:', '28 MARS-only, 18 QtSpim-only (incl. j $ra loop); envp leak in Q8192_P3_R01.'),
        ], size=19, space_after=16)
        add_notes(
            s7, '6:00–7:00 (60 seconds)',
            'To answer the second half of research question two, we cross-checked all 1,347 extractable API slots — 1,248 unique programs — plus all 30 adapted reference controls in native Linux QtSpim 9.1.24 for the ordinary cases only. On the 1,144 comparable triples, MARS and QtSpim agreed on 1,137 — 99.39 percent. '
            'That headline number is deceptive if you ignore the denominator. First, 294 of those 1,137 matches were shared failures where both simulators agreed on a wrong output. Second, excluding 203 uncompared slots hides 46 parse asymmetries: 28 accepted only by MARS and 18 accepted only by QtSpim, including Qoff_A2_R07 where j $ra turned into a loop. Third, all seven value divergences across six unique programs came from undefined reads — five out-of-bounds array reads like Cohere_V6_R03 returning 17 versus 21, and Gemini_L2_R04 reading an uninitialized stack byte via lb, returning 0 in MARS versus 56 archived, 44 in our Windows pre-test, and 0 in our live video take.'
        )

        # ----------------------------------------------------------
        # SLIDE 8 — 1:00 (60s) — Delay Model (~140 note words)
        # ----------------------------------------------------------
        s8 = prs.slides.add_slide(BLANK)
        add_header(s8, 'Single-Cycle Delay Model', '800 ps Critical Path & Dynamic multu Cost', 8)
        s8.shapes.add_picture(str(cdir / 'delay.png'), Inches(0.58), Inches(1.50), width=Inches(6.05))
        s8.shapes.add_picture(str(cdir / 'path.png'), Inches(0.58), Inches(4.92), width=Inches(6.05))
        add_card(s8, 6.95, 1.52, 5.73, 5.00)
        add_text(s8, 7.25, 1.80, 5.15, 0.45, 'Traced Dynamic Examples', size=22, bold=True, color=NAVY)
        add_bullets(s8, 7.25, 2.42, 5.15, 3.85, [
            ('A6 sign-extend:', 'Ref 4 instr = 3.2 ns; GPT Light 3 = 2.4 ns.'),
            ('L3 (x = 10⁶):', '52 instr = 41.6 ns → 190.4 ns (mult-32).'),
            ('V1 (n = 16):', '83 instr = 66.4 ns (linear in n).'),
            ('Full passers:', 'GPT 9.16–9.56 ns vs Gemini 19.44 ns.'),
        ], size=19, space_after=20)
        add_notes(
            s8, '7:00–8:00 (60 seconds)',
            'We tie the study directly back to ECE342 hardware architecture using Patterson and Hennessy’s textbook single-cycle load critical path: 200 picoseconds instruction fetch, 100 register read, 200 ALU, 200 data memory, and 100 write-back, totaling 800 picoseconds or 1.25 gigahertz. '
            'Across all 30 reference bodies, static latency averages from 5.07 nanoseconds for Arithmetic up to 14.40 nanoseconds for Procedures, peaking at 28 nanoseconds for L6. Across our 1,565 full-bank passers, GPT-6.3 produced the shortest code at 9.16 to 9.56 nanoseconds, Qwen4 ranged from 12.14 to 16.27, Cohere averaged 16.36, and Gemini averaged 19.44 nanoseconds. '
            'For task A6, the reference executes four non-NOP instructions, or 3.2 nanoseconds, while GPT Light executes three instructions, or 2.4 nanoseconds. Dynamic tracing highlights why static length is insufficient: magic-constant multu pushes L3 on one million from 41.6 nanoseconds up to 190.4 nanoseconds under a 32-cycle multiplier assumption.'
        )

        # ----------------------------------------------------------
        # SLIDE 9 — 1:00 (60s) — Limitations & Deviations (~145 note words)
        # ----------------------------------------------------------
        s9 = prs.slides.add_slide(BLANK)
        add_header(s9, 'Limitations & Scope Gaps', 'Honest Deviations from the Project 5 Brief', 9)
        add_card(s9, 0.65, 1.58, 5.82, 4.95)
        add_text(s9, 0.95, 1.85, 5.2, 0.45, 'Five Brief Deviations', size=22, bold=True, color=VERM)
        add_bullets(s9, 0.95, 2.48, 5.2, 3.8, [
            ('1. Task layout:', '30 tasks in 5 families + post-hoc tiers.'),
            ('2. Prompt arm:', 'Detailed specs only (no plain English).'),
            ('3. ISA scope:', 'No recursion, byte/halfword, or syscalls.'),
            ('4. QtSpim:', 'API O3 only (98.9% MARS-only).'),
            ('5. Feedback:', '0–3 repair rounds not executed.'),
        ], size=19, space_after=15)
        add_card(s9, 6.86, 1.58, 5.82, 4.95)
        add_text(s9, 7.16, 1.85, 5.2, 0.45, 'Key Methodological Limits', size=22, bold=True, color=NAVY)
        add_bullets(s9, 7.16, 2.48, 5.2, 3.8, [
            ('Chat UI:', 'No snapshot IDs/seeds; 30.7% duplicates.'),
            ('Extraction:', 'Strict unfenced drops Cohere 67 → 0.'),
            ('Semantic audit:', '327 / 330 rely on outcome flags.'),
            ('Templates ready:', 'Extensions_Kit/ ships unexecuted arms.'),
        ], size=19, space_after=18)
        add_notes(
            s9, '8:00–9:00 (60 seconds)',
            'Rigorous engineering means disclosing every limitation upfront. First, instead of 15 tasks across three pre-assigned difficulty levels, we ran 30 tasks in five content families and added clearly labeled post-hoc tertiles. Second, we tested one detailed prompt per task without a paired plain-English prompt arm. Third, none of the 30 reference solutions use recursion, byte or halfword operations, or syscalls — only P3, P4, and P6 invoke a helper using the stack pointer. Fourth, QtSpim API replay covered O3 only, leaving 264 of 267 positions — 98.9 percent — in MARS only. Fifth, no live API budget was allocated for three-round feedback repair, so pass-after-feedback is reported as N/A. '
            'We also disclose strict extraction sensitivity — requiring unfenced probe headers drops Cohere from 67 passes to zero while Gemini keeps all 234 — and unexecuted ready-to-run templates for plain prompts, recursion, memory, syscalls, and repair are archived inside Extensions_Kit.'
        )

        # ----------------------------------------------------------
        # SLIDE 10 — 1:00 (60s) — Conclusion (~135 note words)
        # ----------------------------------------------------------
        s10 = prs.slides.add_slide(BLANK)
        add_header(s10, 'Conclusion', 'Three Findings & Fully Reproducible Package', 10)
        for x, accent, htxt, btxt in [
            (0.65, BLUE, '1. Boundary Risk', '190 of 871 O3 passers (21.8%) failed E8; equal-budget CI crosses zero.'),
            (4.78, VERM, '2. 682-Slot Taxonomy', 'Logic, RISC-V srli, trapping ops, misaligned offsets, unsaved $s/$ra.'),
            (8.91, TEAL, '3. Dual Simulators', '99.39% match hides 46 parse asymmetries & 7 undefined reads.'),
        ]:
            add_card(s10, x, 1.65, 3.77, 3.15)
            add_bar(s10, x, 1.65, 3.77, 0.12, accent)
            add_text(s10, x + 0.28, 2.00, 3.2, 0.55, htxt, size=22, bold=True, color=NAVY)
            add_text(s10, x + 0.28, 2.70, 3.2, 1.85, btxt, size=19, color=DARK)

        add_card(s10, 0.65, 5.18, 12.03, 1.38, fill=NAVY, border=NAVY)
        add_text(s10, 0.90, 5.38, 11.53, 0.48,
                 '5-Page IEEE Paper  ·  13-Sheet Workbook  ·  1080p Walkthrough Video  ·  SHA-256 Verified',
                 size=19, bold=True, color=WHITE, align=PP_ALIGN.CENTER)
        add_text(s10, 0.90, 5.93, 11.53, 0.45,
                 'github.com/Bahaa-E/mips32-llm-testing-research   ·   Release v1.0.1   ·   python -B verify.py',
                 size=18, color=RGBColor(0xCB, 0xD5, 0xE1), align=PP_ALIGN.CENTER)
        add_notes(
            s10, '9:00–10:00 (60 seconds)',
            'To summarize, our study delivers three concrete findings. First, ordinary classroom tests are not enough: 190 of 871 ordinary API passers — 21.81 percent — failed eight targeted boundary tests, while at equal budget the gap of plus 1.22 percentage points crosses zero from minus 0.59 to plus 3.14, so superiority is not established. Second, our exhaustive 682-slot taxonomy documents real, actionable MIPS32 failure modes with zero unresolved runtime exceptions. Third, simulator agreement alone does not prove correctness, because MARS and QtSpim share 294 failures while diverging on parse rules and undefined memory reads. '
            'Everything — the 5-page IEEE paper, 13-sheet formula workbook, 1080p walkthrough video, interactive GitHub Pages site, source code, and SHA-256 manifest — is publicly available under release v1.0.1 and verified by running python -B verify.py. Thank you, and we welcome your questions.'
        )

        prs.core_properties.author = 'ECE342 Research Team'
        prs.core_properties.last_modified_by = 'ECE342 Research Team'
        prs.core_properties.title = 'Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code'
        prs.save(OUT_PPTX)

        total_w = sum(len(s.notes_slide.notes_text_frame.text.split()) for s in prs.slides)
        print(f'Saved {OUT_PPTX} ({OUT_PPTX.stat().st_size:,} bytes, {len(prs.slides)} slides, {total_w} total note words incl. timing tags)')


if __name__ == '__main__':
    build()
