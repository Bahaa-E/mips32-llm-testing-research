"""Build clean, minimal 10-minute (10-slide, 600s notes) ECE342 Project 5 presentation deck."""
from pathlib import Path
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

OUT_DIR = Path(__file__).resolve().parent.parent
OUT_DIR.mkdir(parents=True, exist_ok=True)
FIG_DIR = Path(__file__).resolve().parent / '_slide_pngs'
OUT_PPTX = OUT_DIR / 'MIPS_Presentation.pptx'

# Palette (matches IEEE paper matplotlib palette)
NAVY   = RGBColor(0x1F, 0x3A, 0x5F)
BLUE   = RGBColor(0x00, 0x72, 0xB2)
VERM   = RGBColor(0xD5, 0x5E, 0x00)
TEAL   = RGBColor(0x00, 0x9E, 0x73)
BG     = RGBColor(0xFF, 0xFF, 0xFF)
CARD   = RGBColor(0xF4, 0xF6, 0xF9)
BORDER = RGBColor(0xD0, 0xD7, 0xDE)
DARK   = RGBColor(0x1A, 0x20, 0x2C)
MUTED  = RGBColor(0x55, 0x60, 0x70)
WHITE  = RGBColor(0xFF, 0xFF, 0xFF)

FONT = 'Calibri'

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
BLANK = prs.slide_layouts[6]


def set_bg(slide, color=BG):
    bg = slide.background
    fill = bg.fill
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
    sh.line.width = Pt(1.0)
    return sh


def add_text(slide, x, y, w, h, text, size=16, bold=False, italic=False, color=DARK, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP):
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


def add_bullets(slide, x, y, w, h, items, size=15, space_after=8, color=DARK):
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
    add_bar(slide, 0, 0, 13.333, 0.12, NAVY)
    add_text(slide, 0.7, 0.30, 9.5, 0.32, kicker.upper(), size=11, bold=True, color=BLUE)
    add_text(slide, 0.7, 0.56, 11.8, 0.62, title, size=27, bold=True, color=NAVY)
    add_bar(slide, 0.7, 1.24, 11.93, 0.025, BORDER)
    # Footer
    add_text(slide, 0.7, 7.05, 9.0, 0.3, 'ECE342 Computer Organization  ·  Nile University  ·  Fall 2026', size=10, color=MUTED)
    add_text(slide, 11.8, 7.05, 0.85, 0.3, f'{slide_num} / 10', size=10, bold=True, color=NAVY, align=PP_ALIGN.RIGHT)


def add_notes(slide, timing, text):
    ns = slide.notes_slide
    ns.notes_text_frame.text = f'[Timing: {timing}]\n\n{text}'


def add_kpi(slide, x, y, w, h, val, label, sub='', accent=BLUE):
    add_card(slide, x, y, w, h)
    add_bar(slide, x, y, 0.09, h, accent)
    add_text(slide, x + 0.22, y + 0.14, w - 0.32, 0.55, val, size=28, bold=True, color=accent)
    add_text(slide, x + 0.22, y + 0.72, w - 0.32, 0.34, label, size=12.5, bold=True, color=DARK)
    if sub:
        add_text(slide, x + 0.22, y + 1.04, w - 0.32, 0.32, sub, size=10.5, color=MUTED)


def add_table(slide, x, y, w, h, headers, rows, col_widths=None, font_size=11.5):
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
            r.font.bold = (c == 0 and 'Total' in str(val))
            r.font.color.rgb = DARK
    return tbl


# ==================================================================
# SLIDE 1 (0:45 = 45s): Title & Problem
# ==================================================================
s1 = prs.slides.add_slide(BLANK)
set_bg(s1, NAVY)
add_bar(s1, 0, 0, 0.22, 7.5, VERM)
add_text(s1, 0.9, 1.35, 11.2, 0.45, 'ECE342 COMPUTER ORGANIZATION  ·  PROJECT 5  ·  NILE UNIVERSITY  ·  FALL 2026', size=12, bold=True, color=RGBColor(0xA3, 0xC4, 0xDC))
add_text(s1, 0.9, 1.95, 11.4, 1.85, 'Beyond Basic Testing:\nHow Correct Is LLM-Generated\nMIPS32 Assembly?', size=42, bold=True, color=WHITE)
add_bar(s1, 0.9, 4.10, 3.2, 0.06, VERM)
add_text(s1, 0.9, 4.38, 10.6, 0.95,
         'Passing three ordinary examples is not correctness: a generated digit counter passed O3\n'
         'yet failed at x = 0; another passed every targeted test yet failed all 32 random groups.',
         size=17, italic=True, color=RGBColor(0xE2, 0xE8, 0xF0))
add_text(s1, 0.9, 5.75, 11.0, 0.85,
         'Bahaa Eldin Mohamed  ·  Mazen Mohammed  ·  Hazem Ayman\n'
         'Ahmed Essam  ·  Mohamed Tarek     |     Instructor: Dr. Salma Moustafa',
         size=13, color=RGBColor(0xCB, 0xD5, 0xE1))
add_notes(s1, '0:45 (45 seconds)',
          'Open with the core motivation: LLM-generated MIPS32 procedures frequently pass simple classroom examples while hiding boundary crashes, ABI corruption, or simulator-dependent bugs. Introduce our 5-person team and Nile University ECE342 Project 5 scope: 30 tasks, 4 model families, 2,400 planned slots, 682-slot taxonomy, and cross-simulator verification in MARS 4.5 and QtSpim 9.1.24.')

# ==================================================================
# SLIDE 2 (1:00 = 60s): Benchmark & Models
# ==================================================================
s2 = prs.slides.add_slide(BLANK)
add_header(s2, 'Benchmark & Models', '30 MIPS32 Tasks × 4 Model Families × 2,400 Planned Slots', 2)
add_kpi(s2, 0.7, 1.55, 2.75, 1.42, '30', 'Task Contracts', '5 families × 6 (A, L, V, P, R)', BLUE)
add_kpi(s2, 3.75, 1.55, 2.75, 1.42, '8', 'Conditions', '3 chat tiers + 5 API arms', TEAL)
add_kpi(s2, 6.80, 1.55, 2.75, 1.42, '2,400', 'Planned Slots', '900 chat UI + 1,500 fresh API', NAVY)
add_kpi(s2, 9.85, 1.55, 2.78, 1.42, '2,398', 'Returned', '2 Q4096 ambiguous timeouts', VERM)

add_table(s2, 0.7, 3.30, 11.93, 2.85,
          ['Condition', 'Model ID', 'Track / Weights', 'License', 'Tok. Cap', 'Key Collection Note'],
          [
              ['GPT L / M / H', 'GPT-6.3 (chat UI)', 'Commercial (closed)', 'Proprietary', 'UI', 'Shared context; 30.7% duplicate hashes'],
              ['Gemini', 'gemini-3.1-flash-lite', 'Commercial (closed)', 'Proprietary', '4,096', '300 raw responses; temp 0.2'],
              ['Cohere', 'command-a-03-2025', 'Open-weight (API)', 'CC-BY-NC 4.0', '4,096', 'All 300 Markdown-fenced; n omitted'],
              ['Q4096 on', 'qwen/qwen4-35b-a3b', 'Open-weight (API)', 'Apache 2.0', '4,096', '114 length stops, 88 empty, 2 uncertain'],
              ['Q8192 on', 'qwen/qwen4-35b-a3b', 'Open-weight (API)', 'Apache 2.0', '8,192', '26 length stops, 3,402.3 avg reas. tok.'],
              ['Q8192 off', 'qwen/qwen4-35b-a3b', 'Open-weight (API)', 'Apache 2.0', '8,192', 'Thinking disabled; 1 length, 0 empty'],
          ],
          col_widths=[1.65, 2.45, 1.95, 1.45, 1.0, 3.43], font_size=11.5)
add_text(s2, 0.7, 6.32, 11.9, 0.45,
         'Dates: Chat batches Dec 15–16, 2026; API runs Dec 17–18, 2026 UTC. Earlier 450-slot pilot (512-token cap) excluded in full.',
         size=11.5, italic=True, color=MUTED)
add_notes(s2, '1:00 (60 seconds)',
          'Walk through the benchmark design: 30 standalone MIPS32 procedures across 5 content families (Arithmetic, Loops, Vectors, Procedures, Remaining), 10 samples per task per condition. Contrast the 2 commercial closed-weight models with 2 open-weight models accessed via hosted APIs (note licenses: Cohere CC-BY-NC 4.0, Qwen Apache 2.0). Highlight why Q4096 lost 114 responses to length stops (88 empty): Q8192 used 3,402.3 mean reasoning tokens out of 3,898.5 total completion tokens.')

# ==================================================================
# SLIDE 3 (1:00 = 60s): Method
# ==================================================================
s3 = prs.slides.add_slide(BLANK)
add_header(s3, 'Evaluation Method', 'Three-Stage Test Bank, ABI Masks, and Equal-Budget Metric', 3)

add_card(s3, 0.7, 1.55, 5.75, 4.9)
add_text(s3, 0.98, 1.78, 5.2, 0.4, 'Execution Pipeline', size=17, bold=True, color=NAVY)
add_bullets(s3, 0.98, 2.30, 5.2, 3.85, [
    ('MARS 4.5 (primary):', 'Pseudo-ops on, delayed branching off, 8,192-step limit. All 30 references pass all 8,010 positions.'),
    ('Test Bank (267/task):', 'O3 (3 ordinary) + E8 (8 targeted boundary) + R256 (32 random groups of 8).'),
    ('3-Bit State Mask:', 'Bit 1 = ABI regs ($s0–$s7, $fp, $gp, $ra, 8-byte $sp); Bit 2 = read-only array; Bit 4 = helper call count.'),
    ('QtSpim 9.1.24:', 'Replayed O3 across all 1,347 extractable API slots, 900 chat slots, and 30 adapted controls.'),
    ('Independent Check:', 'Command-line JVMs reproduced 438 distinct (slot, position) checks (439 rows).'),
], size=14, space_after=14)

add_card(s3, 6.85, 1.55, 5.78, 4.9)
add_text(s3, 7.13, 1.78, 5.2, 0.4, 'Metrics & Statistical Testing', size=17, bold=True, color=NAVY)
add_card(s3, 7.13, 2.40, 5.22, 1.20, fill=WHITE, border=BLUE)
add_text(s3, 7.28, 2.52, 4.92, 0.95,
         'D = (100 / n) · Σ [ E(i) − (1/32) · Σ R(i, g) ]     (Eq. 1)\n'
         'Targeted minus random wrong-word detection (pp)',
         size=13.5, bold=True, color=NAVY, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
add_bullets(s3, 7.13, 3.85, 5.2, 2.4, [
    ('pass@1:', 'Unbiased k = 1 estimator (c / n) over all n = 300 planned slots per condition.'),
    ('Paired API set (n = 771):', 'O3 passers returning clean P/W words on all 264 extra inputs (E8 + R256).'),
    ('Bootstrap CIs:', '10,000 task-clustered resamples (seed 342) to account for within-task correlation.'),
], size=14, space_after=12)
add_notes(s3, '1:00 (60 seconds)',
          'Explain our frozen harness: every procedure runs in MARS 4.5 with an 8,192-step cap against O3 (3 ordinary), E8 (8 targeted boundary), and R256 (32 random groups of 8). Emphasize the 3-bit state mask that catches silent ABI corruption, array mutation, and helper miscounts even when $v0 looks right. Explain Eq. (1): D compares E8 vs the average of 32 equal-budget random groups across the 771 clean-output paired API procedures, with 10,000 task-clustered bootstrap draws (seed 342).')

# ==================================================================
# SLIDE 4 (1:00 = 60s): Pass@1 Results
# ==================================================================
s4 = prs.slides.add_slide(BLANK)
add_header(s4, 'RQ1 · Pass@1 Results', 'API Full-Bank pass@1 Spans 22.3%–78.0% (Chat Batches: 100%)', 4)
s4.shapes.add_picture(str(FIG_DIR / 'rates.png'), Inches(0.80), Inches(1.46), width=Inches(5.45))
s4.shapes.add_picture(str(FIG_DIR / 'heatmap.png'), Inches(6.75), Inches(1.46), width=Inches(5.80))
add_text(s4, 0.70, 6.28, 11.9, 0.62,
         'API subtotal: 871/1,500 O3 (58.1%) → 681/1,500 O3+E8 (45.4%) → 665/1,500 All-267 (44.3%).  '
         'Post-hoc derived API tiers: Easy 69.8% · Medium 40.0% · Hard 23.2% (Cohere 1.0%, Qoff 3.0% on Hard).',
         size=12.5, bold=True, color=NAVY)
add_notes(s4, '1:00 (60 seconds)',
          'Highlight the two main takeaways from Figures 1 and 2. First, shared-context chat batches hit 900/900 (100%), but lack provenance and contain 30.7% duplicate hashes. Under independent API evaluation, full-bank pass@1 drops sharply from 58.1% at O3 to 45.4% at O3+E8 and 44.3% across all 267 cases—ranging from 22.3% (Cohere) to 78.0% (Gemini). Disabling thinking at 8k tokens raised code extraction (293 vs 270) but slashed O3+E8 pass@1 (24.3% vs 60.7%). Family averages span 34.7% (Loops) to 49.0% (Vectors/Remaining).')

# ==================================================================
# SLIDE 5 (1:00 = 60s): Targeted vs Random
# ==================================================================
s5 = prs.slides.add_slide(BLANK)
add_header(s5, 'RQ3 · Equal-Budget Testing', 'Targeted Slightly Leads Random (+1.22 pp), CI Crosses Zero', 5)
s5.shapes.add_picture(str(FIG_DIR / 'difference.png'), Inches(0.65), Inches(1.52), width=Inches(6.20))
s5.shapes.add_picture(str(FIG_DIR / 'budget.png'), Inches(7.05), Inches(1.62), width=Inches(5.60))

add_kpi(s5, 0.70, 5.58, 2.85, 1.25, '95 vs 85.59', 'E8 vs Random Mean', '12.32% vs 11.10% (n=771)', VERM)
add_kpi(s5, 3.72, 5.58, 2.85, 1.25, '+1.22 pp', 'Detection Gap D', '95% CI: [−0.59, +3.14] pp', BLUE)
add_kpi(s5, 6.74, 5.58, 2.85, 1.25, '190 / 871', 'O3 → E8 Losses', '96 word · 76 exc · 18 limit', NAVY)
add_kpi(s5, 9.76, 5.58, 2.87, 1.25, '16', 'R256-Only Failures', 'Missed by O3 + E8 combined', TEAL)
add_notes(s5, '1:00 (60 seconds)',
          'Walk through Figure 3 and Figure 4. Among 771 paired API procedures returning clean words on all 264 extra cases, targeted E8 flagged 95 (12.32%) versus 85.59 mean (11.10%) for eight random tests—a gap of +1.22 percentage points, with a task-clustered 95% CI crossing zero (-0.59 to +3.14 pp). Five of seven sensitivity checks also cross zero. Arithmetic drove 60/95 targeted hits, while Vectors slightly favored random (20.09 vs 18). Overall, 190 of 871 O3 passers failed E8 (96 wrong words, 76 exceptions, 18 step limits) and 16 more failed R256 only.')

# ==================================================================
# SLIDE 6 (1:15 = 75s): Bug Taxonomy (682 slots)
# ==================================================================
s6 = prs.slides.add_slide(BLANK)
add_header(s6, 'RQ2 · Bug Taxonomy', 'All 682 Failing/Rejected API Slots Classified with Real Examples', 6)
s6.shapes.add_picture(str(FIG_DIR / 'taxonomy.png'), Inches(0.58), Inches(1.52), width=Inches(5.85))
add_table(s6, 6.62, 1.52, 6.02, 4.78,
          ['Defect Class', 'Slots', 'Verified Real Example'],
          [
              ['Semantic / logic', '330', 'Cohere_A2_R04, Q8192_L3_R01'],
              ['Syntax / assembler', '107', 'Q4096_L1_R06 (RISC-V srli)'],
              ['Trapping add/sub/neg*', '70', 'Cohere_L3_R08 (neg INT_MIN)'],
              ['Infinite loop / limit', '63', 'Cohere_L3_R10 (missing mflo)'],
              ['Call conv. / helper', '61', 'Cohere_P6_R01 ($a1 clobbered)'],
              ['$s not saved', '37', 'Cohere_P4_R01, Qoff_L3_R04'],
              ['Stack misuse', '7', 'Qoff_V5_R04 (frame overwrite)'],
              ['Off-by-one loop', '6', 'Cohere_V6_R03 (OOB read)'],
              ['$ra not saved', '1', 'Qoff_R2_R09 (jal p_carry)'],
              ['Misaligned (RCA rt.)', '6*', 'Cohere_V1_R06 (3*$a1 offset)'],
              ['Width / Syscall', '0 / 0', 'Gemini_L2_R04 (lb) / forbidden'],
          ],
          col_widths=[2.18, 0.80, 3.04], font_size=10.5)
add_text(s6, 0.70, 6.42, 11.9, 0.42,
         '*RCA cross-check resolves the 70 trapping slots into 57 overflow + 6 runtime misaligned accesses + 3 invalid ptrs + 4 stack traps. '
         '29 slots manually audited; 0 unresolved runtime exceptions; 311 secondary multi-label tags.',
         size=10.5, italic=True, color=MUTED)
add_notes(s6, '1:15 (75 seconds)',
          'Spend 75 seconds here—the bug taxonomy is the centerpiece of Project 5. Every single one of the 682 failing or rejected extracted API slots (1,347 minus 665) is classified in Evidence/Bug_Taxonomy.csv with 29 manual line-by-line audits, 0 unresolved runtime exceptions (after auditing Cohere_L3_R08 and Q4096_L6_R07 as neg trapping on INT_MIN), and 311 secondary multi-label tags. Call out concrete real examples for every brief category: RISC-V srli, missing mflo loop, frame self-overwrite, $ra clobber, off-by-one V6_R03, runtime misaligned Cohere_V1_R06 (computing 3*$a1 instead of 4*($a1-1)), and the sole byte load lb in Gemini_L2_R04. Wrong syscall = 0 because syscalls were forbidden by the prompt.')

# ==================================================================
# SLIDE 7 (1:00 = 60s): QtSpim vs MARS
# ==================================================================
s7 = prs.slides.add_slide(BLANK)
add_header(s7, 'RQ2 · Cross-Simulator Check', '99.39% Comparable Match Hides 46 Parse Asymmetries & 7 Value Diffs', 7)
add_kpi(s7, 0.70, 1.55, 2.78, 1.38, '1,137 / 1,144', 'Exact Matches (O3)', '99.39% (incl. 294 shared fails)', TEAL)
add_kpi(s7, 3.74, 1.55, 2.78, 1.38, '46', 'Parse Asymmetries', '28 MARS-only · 18 QtSpim-only', VERM)
add_kpi(s7, 6.78, 1.55, 2.78, 1.38, '7', 'Value Differences', '6 unique programs (all undef.)', BLUE)
add_kpi(s7, 9.82, 1.55, 2.81, 1.38, '203', 'Uncompared Slots', 'Excluded from 99.39% ratio', NAVY)

add_table(s7, 0.70, 3.22, 6.25, 3.45,
          ['QtSpim Status', 'MARS Category', 'Comp.', 'Uniq.', 'Slots'],
          [
              ['pass', '3 outputs', 'match', '780', '843'],
              ['failed_test', '3 outputs', 'match', '271', '294'],
              ['parse_error', 'parse rej.', 'uncmp.', '88', '89'],
              ['parse_error', '3 outputs', 'uncmp.', '26', '28'],
              ['timed_out', 'loop (L)', 'uncmp.', '21', '22'],
              ['runtime_error', 'loop (L)', 'uncmp.', '15', '22'],
              ['runtime_error', 'excep. (X)', 'uncmp.', '21', '21'],
              ['pass/fail/rt/to', 'parse rej.', 'uncmp.', '18', '18'],
              ['failed_test', '3 outputs', 'diff.', '6', '7'],
              ['failed_test / rt', 'L / 3 out', 'uncmp.', '2', '3'],
          ],
          col_widths=[1.82, 1.68, 0.95, 0.85, 0.95], font_size=10.5)

add_card(s7, 7.25, 3.22, 5.38, 3.45)
add_text(s7, 7.50, 3.42, 4.9, 0.38, 'Why Did 7 Slots Diverge in Value?', size=15.5, bold=True, color=NAVY)
add_bullets(s7, 7.50, 3.92, 4.9, 2.55, [
    ('5 OOB Array Reads:', 'Cohere_V6_R03/R04/R09 (17 vs 21), Q4096_P6_R09 (19 vs 31), Q4096_R6_R09 & Qoff_R6_R10 (7 vs 3).'),
    ('1 Uninit Stack Byte:', 'Gemini_L2_R04 reads 0($sp) via lb (0 MARS vs 56 QtSpim).'),
    ('Other Notable Gaps:', 'Qoff_A2_R07 (j $ra → jr $ra loop); Q8192_P3_R01 (envp in $a2).'),
], size=12.8, space_after=12)
add_notes(s7, '1:00 (60 seconds)',
          'Explain the cross-simulator finding: on O3 alone (1,347 API slots, 1,248 unique programs; 30/30 adapted controls passed), 1,137 of 1,144 comparable triples matched (99.39%, including 294 shared failures). However, the 203 uncompared slots hide real simulator asymmetry: 46 parse asymmetries (28 MARS-only, 18 QtSpim-only), 22 MARS step-limits turning into QtSpim runtime errors, and 1 envp leak in $a2. All 7 value differences across 6 unique programs trace to undefined reads (5 OOB array reads + 1 uninitialized stack byte via lb). Note honestly that E8 and R256 (98.9% of positions) remain MARS-only.')

# ==================================================================
# SLIDE 8 (1:00 = 60s): Delay Model
# ==================================================================
s8 = prs.slides.add_slide(BLANK)
add_header(s8, 'Single-Cycle Delay Model', 'Static Latency Misses Loops and Multi-Cycle multu Cost', 8)
s8.shapes.add_picture(str(FIG_DIR / 'delay.png'), Inches(0.60), Inches(1.50), width=Inches(6.05))
s8.shapes.add_picture(str(FIG_DIR / 'path.png'), Inches(0.68), Inches(4.95), width=Inches(5.85))

add_table(s8, 6.85, 1.55, 5.78, 2.75,
          ['Task (Ref)', 'Input', 'Dyn. Instr.', '1-cyc (ns)', 'mult-32 (ns)'],
          [
              ['A6', 'any x', '4', '3.2', '3.2'],
              ['A1', 'any (x,y)', '15', '12.0', '12.0'],
              ['L3', 'x = 0 / |x|<10', '7', '5.6', '5.6'],
              ['L3', 'x = 42 (1 multu)', '17', '13.6', '38.4'],
              ['L3', 'x = 10⁶ (6 multu)', '52', '41.6', '190.4'],
              ['V1', 'n = 0 / 8 / 16', '3/43/83', '2.4/34.4/66.4', 'same'],
              ['P3', 'n = 8 (body)', '65', '52.0', '52.0'],
          ],
          col_widths=[1.05, 1.65, 1.0, 1.08, 1.0], font_size=10.5)

add_card(s8, 6.85, 4.58, 5.78, 2.02)
add_text(s8, 7.10, 4.75, 5.3, 0.36, '1,565 Full-Bank Passers (Static Mean)', size=14.5, bold=True, color=NAVY)
add_bullets(s8, 7.10, 5.18, 5.3, 1.3, [
    ('GPT-6.3 L/M/H:', '9.16 – 9.56 ns  (11.45 – 11.95 instr.)'),
    ('Qwen4 (on / off):', '12.14 (4k) · 13.71 (8k) · 16.27 ns (off)'),
    ('Cohere / Gemini:', '16.36 ns (20.45) · 19.44 ns (24.29 instr.)'),
], size=12.5, space_after=6)
add_notes(s8, '1:00 (60 seconds)',
          'Connect back to ECE342 hardware concepts using Patterson & Hennessy’s 800 ps single-cycle load critical path (IF 200, ID 100, EX 200, MEM 200, WB 100 ps). Across the 30 references, static body latency averages 5.07 ns (A) to 14.40 ns (P), peaking at 28.00 ns (L6). Across the 1,565 full passers, GPT produced the most concise code (9.16–9.56 ns) while Gemini was longest (19.44 ns). Dynamic tracing shows why static length is insufficient: L3(1,000,000) jumps from 41.6 ns under 1-cycle assumptions to 190.4 ns when charging 32 cycles per magic-constant multu.')

# ==================================================================
# SLIDE 9 (1:00 = 60s): Limitations & Deviations
# ==================================================================
s9 = prs.slides.add_slide(BLANK)
add_header(s9, 'Limitations & Scope Gaps', 'Honest Deviations from the ECE342 Project 5 Brief', 9)
add_table(s9, 0.70, 1.58, 11.93, 4.25,
          ['Project 5 Brief Axis', 'What We Executed', 'Status / Mitigation'],
          [
              ['15 tasks × 3 difficulty levels', '30 tasks in 5 content families (A, L, V, P, R)', 'Post-hoc derived Easy/Med/Hard tertiles reported'],
              ['2 prompt levels (plain + detailed)', 'Detailed prompt specification only (1 per task)', 'Scope gap; plain templates in Extensions_Kit/'],
              ['Stack / recursion / syscall / width', 'Helpers w/ $sp (P3/P4/P6); 0 recursion/syscall/byte', 'Scope gap; REC/MEM/SYS templates bundled'],
              ['All outputs run in QtSpim', 'O3 only in QtSpim 9.1.24 (264/267 = 98.9% MARS)', 'Scope gap; clearly labeled in text & tables'],
              ['3-round feedback / pass-after-feedback', 'Not executed (no API keys for iterative reruns)', 'Scope gap; run_feedback_loop.py skeleton ready'],
              ['GPT-6.3 chat provenance', 'Shared-context UI batches; no seed/temp/transcript', '30.7% duplicates flagged; analyzed separately'],
          ],
          col_widths=[3.45, 4.35, 4.13], font_size=12.5)
add_text(s9, 0.70, 6.08, 11.9, 0.62,
         'Also note: strict unfenced probe: grading drops Cohere from 67 to 0 passes (Gemini keeps 234). '
         '327 of 330 semantic/logic slots rely on runtime outcome flags pending full line-by-line formal proof.',
         size=12.5, italic=True, color=MUTED)
add_notes(s9, '1:00 (60 seconds)',
          'Be completely transparent about every deviation from the course brief—evaluators reward rigor and honesty. List the 5 unexecuted axes: 30 tasks in content families (with post-hoc derived tertiles), detailed-only prompts, no recursion/syscall/byte-halfword reference tasks, QtSpim O3-only (98.9% MARS-only), and no 3-round feedback loop. Note that unexecuted templates for all of these are packaged in Extensions_Kit/ and strict unfenced extraction sensitivity plus shared-chat provenance are disclosed clearly.')

# ==================================================================
# SLIDE 10 (1:00 = 60s): Conclusion
# ==================================================================
s10 = prs.slides.add_slide(BLANK)
add_header(s10, 'Conclusion', 'Key Takeaways & Reproducible Artifact Package', 10)
add_card(s10, 0.70, 1.65, 3.72, 3.25)
add_bar(s10, 0.70, 1.65, 3.72, 0.10, BLUE)
add_text(s10, 0.95, 1.95, 3.2, 0.50, '1. Basic Tests Miss Bugs', size=17, bold=True, color=NAVY)
add_text(s10, 0.95, 2.55, 3.22, 2.05,
         '190 of 871 O3 passers (21.8%) failed targeted boundary tests, and 16 more failed R256 only. Full-bank API pass@1 spans 22.3% to 78.0%.',
         size=14, color=DARK)

add_card(s10, 4.80, 1.65, 3.72, 3.25)
add_bar(s10, 4.80, 1.65, 3.72, 0.10, VERM)
add_text(s10, 5.05, 1.95, 3.2, 0.50, '2. Real MIPS32 Pitfalls', size=17, bold=True, color=NAVY)
add_text(s10, 5.05, 2.55, 3.22, 2.05,
         'Our 682-slot taxonomy captures logic bugs, RISC-V srli, trapping add/neg, runtime misaligned offsets, unsaved $s/$ra, frame overwrites, and helper clobbers.',
         size=14, color=DARK)

add_card(s10, 8.90, 1.65, 3.73, 3.25)
add_bar(s10, 8.90, 1.65, 3.73, 0.10, TEAL)
add_text(s10, 9.15, 1.95, 3.2, 0.50, '3. Check Simulators', size=17, bold=True, color=NAVY)
add_text(s10, 9.15, 2.55, 3.23, 2.05,
         '99.39% agreement (1,137/1,144) hides 46 parse asymmetries and 7 undefined-read value divergences between MARS 4.5 and QtSpim 9.1.24.',
         size=14, color=DARK)

add_card(s10, 0.70, 5.25, 11.93, 1.32, fill=NAVY, border=NAVY)
add_text(s10, 0.98, 5.45, 11.35, 0.45, 'Reproducible Package:  5-page IEEE Paper  ·  13-Sheet Formula Workbook  ·  2,043 SHA-256 Verified Files', size=15.5, bold=True, color=WHITE, align=PP_ALIGN.CENTER)
add_text(s10, 0.98, 5.95, 11.35, 0.42, 'Run  python -B verify.py  at repo root    |    https://github.com/Bahaa-E/mips32-llm-testing-research  ·  Contact: b.mohamed2433@nu.edu.eg', size=13, color=RGBColor(0xCB, 0xD5, 0xE1), align=PP_ALIGN.CENTER)

add_notes(s10, '1:00 (60 seconds)',
          'Close with three crisp takeaways: (1) basic tests miss over 21% of ordinary passers, (2) our exhaustive 682-slot taxonomy surfaces concrete MIPS32 bugs students and instructors must guard against, and (3) cross-simulator testing matters because undefined reads and parse rules diverge between MARS and QtSpim. Point to the fully verified repository package (`python -B verify.py` checks 2,043 SHA-256 hashes, 5-page paper, and 13-sheet workbook) and open for questions. Total presentation time: 45s + 60s×8 + 75s = 600s = 10:00.')

prs.core_properties.author = 'ECE342 Research Team'
prs.core_properties.last_modified_by = 'ECE342 Research Team'
prs.core_properties.title = 'Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code'
prs.save(OUT_PPTX)
print(f'Saved {OUT_PPTX} ({OUT_PPTX.stat().st_size:,} bytes, {len(prs.slides)} slides)')
