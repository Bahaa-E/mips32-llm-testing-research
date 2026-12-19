"""Generate supplementary vector PDF figures (taxonomy.pdf, heatmap.pdf, delay.pdf)
plus high-DPI PNG copies of all paper figures for MIPS_Presentation.pptx and MIPS_Talk.pdf.
Uses Windows Arial if available, otherwise ReportLab Helvetica fallback.
"""
import csv, os
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
pypdfium2 = None

os.chdir(Path(__file__).resolve().parent)
PAPER = Path('../Paper_Source')
import sys
EXPORT_PNG = '--png' in sys.argv
PNG_DIR = Path('../Source_Code/_slide_figs')
if EXPORT_PNG: PNG_DIR.mkdir(exist_ok=True)

# Register font cleanly
if Path(r'C:\Windows\Fonts\arial.ttf').exists():
    pdfmetrics.registerFont(TTFont('FR', r'C:\Windows\Fonts\arial.ttf'))
    pdfmetrics.registerFont(TTFont('FB', r'C:\Windows\Fonts\arialbd.ttf'))
else:
    FR, FB = 'Helvetica', 'Helvetica-Bold'
FR, FB = ('FR', 'FB') if Path(r'C:\Windows\Fonts\arial.ttf').exists() else ('Helvetica', 'Helvetica-Bold')

NAVY = HexColor('#173550')
TEAL = HexColor('#007568')
AMBER = HexColor('#AD471B')
SLATE = HexColor('#536675')
GRID = HexColor('#DAE3EA')
BG = HexColor('#EDF2F5')

# 1. Paper_Source/taxonomy.pdf — Horizontal bar chart of all 682 failing/rejected API slots
trows = list(csv.DictReader(open('results/bug_taxonomy_summary.csv', encoding='utf-8')))
active = [r for r in trows if int(r['count']) > 0]
active.sort(key=lambda r: int(r['count']))  # ascending so largest at top

c = Canvas(str(PAPER / 'taxonomy.pdf'), pagesize=(250, 148), invariant=1)
c.setFont(FB, 7.2); c.setFillColor(NAVY)
c.drawString(0, 139, 'Bug Taxonomy — All 682 Failing/Rejected API Slots')
c.setFont(FR, 5.6); c.setFillColor(SLATE)
c.drawString(0, 131, '29 verified audits + diagnostics + static candidates (0 unres. exc.)')

x0 = 96
bar_max = 106
max_cnt = max(int(r['count']) for r in active)
row_h = 11.4
for i, r in enumerate(active):
    y = 14 + i * row_h
    lbl = r['bug_class'].replace('Semantic / logic error (wrong word)', 'Semantic / logic error') \
                        .replace('Exception (trapping add/sub/neg)', 'Exception (add/sub/neg)') \
                        .replace('Calling-convention / helper-clobber', 'Calling conv. / helper') \
                        .replace('Runtime exception (unresolved cause)', 'Other exception (unres.)') \
                        .replace('Syntax / assembler error', 'Syntax / assembler error') \
                        .replace('Infinite loop / step limit', 'Infinite loop / limit') \
                        .replace('$s register not saved', '$s reg not saved') \
                        .replace('$ra not saved', '$ra not saved')
    cnt = int(r['count'])
    pct = float(r['pct_of_682'])
    c.setFont(FR, 6.1); c.setFillColor(NAVY)
    c.drawRightString(x0 - 4, y + 2, lbl)
    c.setFillColor(BG)
    c.rect(x0, y, bar_max, 7.4, fill=1, stroke=0)
    col = TEAL if cnt >= 60 else (AMBER if cnt >= 20 else NAVY)
    if 'unresolved' in lbl or 'cand.' in lbl:
        col = HexColor('#6C8EA4')
    c.setFillColor(col)
    c.rect(x0, y, max(1.2, bar_max * cnt / max_cnt), 7.4, fill=1, stroke=0)
    c.setFont(FB, 5.7); c.setFillColor(NAVY)
    c.drawString(x0 + max(1.2, bar_max * cnt / max_cnt) + 2.5, y + 1.8, f'{cnt} ({pct:.1f}%)')
c.save()

# 2. Paper_Source/heatmap.pdf — Model x Family pass@1 (Full 267) matrix
mxf = list(csv.DictReader(open('results/model_x_family.csv', encoding='utf-8')))
cfgs = ['GPT_Light','GPT_Medium','GPT_High','Gemini','Cohere','Q4096','Q8192','Qoff','API_Subtotal']
clabels = ['GPT Light','GPT Med.','GPT High','Gemini','Cohere','Q4096 on','Q8192 on','Q8192 off','API Total']
fams = ['A','L','V','P','R']
fnames = ['Arith (A)','Loops (L)','Vec (V)','Proc (P)','Rem (R)']

def heat_color(pct):
    # interpolate #F5E6DF (0%) -> #E3F0EE (50%) -> #006B5E (100%)
    t = max(0.0, min(1.0, pct / 100.0))
    if t < 0.5:
        u = t / 0.5
        r = int(242 + (205 - 242) * u)
        g = int(214 + (234 - 214) * u)
        b = int(203 + (230 - 203) * u)
    else:
        u = (t - 0.5) / 0.5
        r = int(205 + (0 - 205) * u)
        g = int(234 + (117 - 234) * u)
        b = int(230 + (104 - 230) * u)
    return HexColor(f'#{r:02X}{g:02X}{b:02X}')

c = Canvas(str(PAPER / 'heatmap.pdf'), pagesize=(250, 142), invariant=1)
c.setFont(FB, 7.2); c.setFillColor(NAVY)
c.drawString(0, 133, 'Full-Bank (267-Case) pass@1 by Condition and Family')
x0, cw, ch = 48, 39.5, 11.6
for j, fn in enumerate(fnames):
    c.setFont(FB, 6.2); c.setFillColor(NAVY)
    c.drawCentredString(x0 + j * cw + cw/2, 121, fn)

for i, (cfg, cl) in enumerate(zip(cfgs, clabels)):
    gap = (4 if i >= 3 else 0) + (4 if i >= 8 else 0)
    y = 107 - i * ch - gap
    c.setFont(FB if i == 8 else FR, 6.2); c.setFillColor(NAVY)
    c.drawRightString(x0 - 4, y + 3, cl)
    if i == 3 or i == 8:
        c.setStrokeColor(NAVY); c.setLineWidth(0.5)
        c.line(0, y + ch + 1.5, x0 + 5*cw - 2, y + ch + 1.5)
    for j, fm in enumerate(fams):
        val = float([r['pass1_full267_pct'] for r in mxf if r['config']==cfg and r['family']==fm][0])
        c.setFillColor(heat_color(val))
        c.rect(x0 + j*cw, y, cw - 1.5, ch - 1.2, fill=1, stroke=0)
        c.setFont(FB if (i==8 or val>=75 or val<=20) else FR, 6.0)
        c.setFillColor(HexColor('#FFFFFF') if val >= 78 else NAVY)
        c.drawCentredString(x0 + j*cw + (cw-1.5)/2, y + 2.8, f'{val:.1f}%')
c.save()

# 3. Paper_Source/delay.pdf — Static single-cycle body latency across 5 families (30 reference .s)
dref = list(csv.DictReader(open('results/delay_model.csv', encoding='utf-8')))
c = Canvas(str(PAPER / 'delay.pdf'), pagesize=(250, 96), invariant=1)
c.setFont(FB, 7.0); c.setFillColor(NAVY)
c.drawString(0, 88, 'Static Single-Cycle Body Latency (30 Ref. Procedures, 800 ps/instr)')
c.setFont(FR, 5.4); c.setFillColor(SLATE)
c.drawString(0, 80, 'Excludes delay-slot nops, loops & multi-cycle mult/div (3/6 L tasks use mult/div)')
x0, bw = 42, 144
max_ns = 30.0
for gx in [0, 5, 10, 15, 20, 25, 30]:
    xx = x0 + bw * gx / max_ns
    c.setStrokeColor(GRID); c.setLineWidth(0.4); c.line(xx, 13, xx, 74)
    c.setFont(FR, 5.5); c.setFillColor(SLATE); c.drawCentredString(xx, 5, f'{gx} ns')
for i, (fm, fn) in enumerate(zip(['A','L','V','P','R'], ['Arith (A)','Loops (L)','Vec (V)','Proc (P)','Rem (R)'])):
    vals = [float(r['static_body_ns']) for r in dref if r['family']==fm]
    mn, avg, mx = min(vals), sum(vals)/len(vals), max(vals)
    y = 63 - i * 11.8
    c.setFont(FB, 6.2); c.setFillColor(NAVY); c.drawRightString(x0 - 4, y + 1.5, fn)
    # min-max range bar
    c.setStrokeColor(HexColor('#9CB1C1')); c.setLineWidth(2.0)
    c.line(x0 + bw*mn/max_ns, y+3, x0 + bw*mx/max_ns, y+3)
    # mean marker
    c.setFillColor(AMBER if fm=='L' else TEAL)
    c.circle(x0 + bw*avg/max_ns, y+3, 2.8, fill=1, stroke=0)
    c.setFont(FB, 5.5); c.setFillColor(NAVY)
    c.drawString(x0 + bw*mx/max_ns + 3.0, y + 1.3, f'avg {avg:.1f} (max {mx:.1f})')
c.save()

# Export all 7 vector PDFs to high-DPI PNGs for PPTX/Talk
if EXPORT_PNG:
 import pypdfium2 as pdfium
 for pdf in ['rates','difference','budget','path','taxonomy','heatmap','delay']:
  p = PAPER / f'{pdf}.pdf'
  if p.exists():
   doc = pdfium.PdfDocument(str(p))
   img = doc[0].render(scale=4.0).to_pil()
   img.save(PNG_DIR / f'{pdf}.png')
print('Generated taxonomy.pdf, heatmap.pdf, delay.pdf + 7 PNGs in Source_Code/_slide_figs/')
