"""verify.py checks the archived package and structure; it does not re-run MARS or QtSpim.

Validates SHA-256 checksums, authoritative v1.0.3 paper & LaTeX source, 18-sheet Excel
workbook (8 charts), final presentation, 30 benchmark tasks, 2,400-slot dataset invariants,
1,872 unique assembly files, Extended QtSpim E8+R256 evidence, privacy/security hygiene,
and relative Markdown links.
"""
import csv
import hashlib
import json
import os
import re
import sys
import urllib.parse
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

import openpyxl
from pypdf import PdfReader

os.chdir(Path(__file__).resolve().parent)
if not __debug__:
    sys.exit('Run with Python assertions enabled')

def sha256_file(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()

# 1. SHA-256 manifest verification (SHA256SUMS.txt excludes itself)
manifest_path = Path('SHA256SUMS.txt')
assert manifest_path.exists(), 'Missing SHA256SUMS.txt'
manifest_lines = [l for l in manifest_path.read_text(encoding='utf-8').splitlines() if l.strip()]
checked = 0
for line in manifest_lines:
    h, n = line.split('  ', 1)
    p = Path(n)
    assert p.exists(), f'Missing file listed in SHA256SUMS.txt: {n}'
    got = sha256_file(p)
    assert got == h, f'SHA-256 mismatch for {n}: got {got}, expected {h}'
    checked += 1

# 2. Authoritative final balanced IEEE paper & matching source bundle
paper_pdf = Path('paper/MIPS_IEEE_Balanced.pdf')
assert paper_pdf.exists(), 'Missing paper/MIPS_IEEE_Balanced.pdf'
reader = PdfReader(str(paper_pdf))
assert len(reader.pages) == 6, f'Expected 6 pages, got {len(reader.pages)}'
for i, page in enumerate(reader.pages, 1):
    w, h = float(page.mediabox.width), float(page.mediabox.height)
    assert abs(w - 612.0) < 1.0 and abs(h - 792.0) < 1.0, f'Page {i} not US Letter: {w}x{h}'

pdf_text = '\n'.join(p.extract_text() or '' for p in reader.pages)
authors_in_order = [
    'Bahaa Eldin Mohamed',
    'Mazen Mohammed',
    'Hazem Ayman',
    'Ahmed Essam',
    'Mohamed Tarek',
]
positions = [pdf_text.find(a) for a in authors_in_order]
assert all(pos >= 0 for pos in positions), f'Missing author in PDF: {dict(zip(authors_in_order, positions))}'
assert positions == sorted(positions), f'Authors out of order in PDF: {positions}'
for ref_num in range(1, 19):
    assert f'[{ref_num}]' in pdf_text, f'Missing reference [{ref_num}] in PDF'
assert 'ACKNOWLEDGMENT' in pdf_text, 'Missing ACKNOWLEDGMENT section in PDF'

for rel in [
    'paper/main.tex', 'paper/references.bib', 'paper/IEEEtran.cls', 'paper/generate_figures.py',
    'paper/rates.pdf', 'paper/heatmap.pdf', 'paper/difference.pdf', 'paper/budget.pdf',
    'paper/taxonomy.pdf', 'paper/path.pdf', 'paper/delay.pdf',
]:
    assert Path(rel).exists(), f'Missing {rel}'

bib_entries = re.findall(r'^@\w+\{([^,]+),', Path('paper/references.bib').read_text(encoding='utf-8'), re.M)
assert len(bib_entries) == 18, f'Expected 18 BibTeX entries, got {len(bib_entries)}'
tex_text = Path('paper/main.tex').read_text(encoding='utf-8')
assert '\\begin{thebibliography}{18}' in tex_text, 'Expected 18-entry thebibliography in paper/main.tex'
assert len(list(Path('paper/data').glob('*.csv'))) == 8, 'Expected 8 CSV files in paper/data/'

# 3. Authoritative Excel workbook (18 exact worksheets, 8 charts, 0 external links, 0 errors, 2,400 unique slots)
expected_sheets = [
    'Summary', 'Model_x_Family', 'Funnel', 'Equal_Budget', 'Sensitivity',
    'QtSpim_vs_MARS', 'Bug_Taxonomy', 'Delay_Model', 'Reproducibility', 'Slots_2400',
    'Bug_Ledger_682', 'By_Task_30', 'Lit_Search_Log', 'Level_Mapping',
    'Superseded_PostHoc_Tiers', 'QtSpim_Extended', 'Chart_Sources', 'Charts',
]
xlsx_path = Path('results/MIPS_Results.xlsx')
assert xlsx_path.exists(), 'Missing results/MIPS_Results.xlsx'
with zipfile.ZipFile(xlsx_path) as z:
    assert z.testzip() is None, 'Corrupt XLSX ZIP'
    for path in z.namelist():
        if re.fullmatch(r'xl/worksheets/sheet\d+\.xml', path):
            root = ET.fromstring(z.read(path))
            assert not root.findall('.//{*}c[@t="e"]'), f'Excel error cell in {path}'
        assert not path.startswith('xl/externalLinks/'), f'Unexpected external link in workbook: {path}'

wb = openpyxl.load_workbook(xlsx_path, data_only=True)
assert wb.sheetnames == expected_sheets, f'Sheet mismatch: {wb.sheetnames}'
chart_count = sum(len(wb[n]._charts) for n in wb.sheetnames)
assert chart_count == 8, f'Expected 8 charts, got {chart_count}'
ws_slots = wb['Slots_2400']
slot_ids = [r[0] for r in ws_slots.iter_rows(min_row=2, max_col=1, values_only=True) if r[0] is not None]
assert len(slot_ids) == 2400 and len(set(slot_ids)) == 2400, f'Expected 2,400 unique slots in Slots_2400, got {len(slot_ids)}/{len(set(slot_ids))}'

# 4. Authoritative presentation (10 slides + 10 speaker notes)
pptx_path = Path('presentation/Can we trust AI-generated MIPS code_.pptx')
assert pptx_path.exists(), 'Missing presentation/Can we trust AI-generated MIPS code_.pptx'
with zipfile.ZipFile(pptx_path) as z:
    assert z.testzip() is None, 'Corrupt PPTX ZIP'
    slides = [n for n in z.namelist() if re.fullmatch(r'ppt/slides/slide\d+\.xml', n)]
    notes = [n for n in z.namelist() if re.fullmatch(r'ppt/notesSlides/notesSlide\d+\.xml', n)]
    assert len(slides) == 10 and len(notes) == 10, f'Expected 10 slides/notes, got {len(slides)}/{len(notes)}'

# 5. Benchmark (30 tasks) & dataset invariants
ref_s = list(Path('Source_Code/benchmark').glob('*.s'))
assert len(ref_s) == 30, f'Expected 30 reference .s files, got {len(ref_s)}'
prompts = json.loads(Path('Source_Code/benchmark/prompts.json').read_text(encoding='utf-8'))
assert len(prompts) == 30, f'Expected 30 prompts in prompts.json, got {len(prompts)}'
assert Path('Source_Code/benchmark/task_cards.md').exists(), 'Missing Source_Code/benchmark/task_cards.md'

read_csv = lambda p: list(csv.DictReader(open(p, encoding='utf-8')))
slots = read_csv('Source_Code/results/slots.csv')
assert len(slots) == 2400 and len({r['slot'] for r in slots}) == 2400
received = sum(r['status'] != 'uncertain' for r in slots)
extracted = sum(bool(r['code_sha256']) for r in slots)
assembled = sum(r['MARS'] == 'assembled' for r in slots)
ord_pass = sum(r['ordinary'] == 'PPP' for r in slots)
o3e8_pass = sum(r['ordinary'] == 'PPP' and r['targeted'] == 'PPPPPPPP' for r in slots)
full_pass = sum(r['ordinary'] == 'PPP' and r['targeted'] == 'PPPPPPPP' and r['random'] == 'P' * 256 for r in slots)
full_chat = sum(r['config'].startswith('GPT_') and r['ordinary'] == 'PPP' and r['targeted'] == 'PPPPPPPP' and r['random'] == 'P' * 256 for r in slots)
full_api = full_pass - full_chat

assert received == 2398, f'Expected 2398 received, got {received}'
assert extracted == 2247, f'Expected 2247 extracted, got {extracted}'
assert assembled == 2140, f'Expected 2140 assembled, got {assembled}'
assert ord_pass == 1771, f'Expected 1771 O3 pass, got {ord_pass}'
assert o3e8_pass == 1581, f'Expected 1581 O3+E8 pass, got {o3e8_pass}'
assert full_pass == 1565 and full_chat == 900 and full_api == 665, f'Full-267 mismatch: {full_pass} ({full_chat}+{full_api})'

subj_files = list(Path('Source_Code/subjects').glob('*.s'))
assert len(subj_files) == 1872, f'Expected 1872 unique subjects, got {len(subj_files)}'
for sf in subj_files:
    assert sha256_file(sf) == sf.stem, f'Subject hash mismatch: {sf.name}'
for r in slots:
    if r['code_sha256']:
        assert (Path('Source_Code/subjects') / f"{r['code_sha256']}.s").exists(), f"Missing subject for {r['slot']}"

tax = read_csv('Evidence/Bug_Taxonomy.csv')
assert len(tax) == 682, f'Expected 682 taxonomy rows, got {len(tax)}'

summary = {r['config']: r for r in read_csv('Source_Code/results/summary.csv')}
assert int(summary['All']['paired']) == 1671
assert int(summary['All']['target_wrong']) == 95
assert abs(float(summary['All']['random_mean']) - 85.59375) < 1e-9

# 6. Extended QtSpim E8+R256 invariants
ext_dir = Path('Extension/results')
ext_sums = [l for l in (ext_dir / 'EXTENSION_SHA256SUMS.txt').read_text(encoding='utf-8').splitlines() if l.strip()]
assert len(ext_sums) == 11, f'Expected 11 entries in EXTENSION_SHA256SUMS.txt, got {len(ext_sums)}'
for line in ext_sums:
    d, fn = line.split(None, 1)
    assert sha256_file(ext_dir / fn) == d, f'Extension hash mismatch: {fn}'

ext_sum_rows = {r['scope']: r for r in read_csv(ext_dir / 'qtspim_e8_r256_summary.csv')}
tot = ext_sum_rows['Unique_API_Total (780 progs)']
assert int(tot['planned_positions']) == 205920
assert int(tot['executed_positions']) == 204128
assert int(tot['value_difference']) == 734
assert int(tot['qtspim_exc_or_parse']) == 74

dis_rows = read_csv(ext_dir / 'qtspim_e8_r256_disagreements.csv')
assert len(dis_rows) == 814, f'Expected 814 disagreements, got {len(dis_rows)}'
val_d = sum(r['category'] == 'value_difference' for r in dis_rows)
exc_d = sum(r['category'] == 'qtspim_exception_vs_mars_L' for r in dis_rows)
oth_d = len(dis_rows) - val_d - exc_d
assert (val_d, exc_d, oth_d) == (734, 74, 6), f'Disagreement breakdown mismatch: {(val_d, exc_d, oth_d)}'
prop_d = sum(r['evidence_label'] == 'PROPOSED' for r in dis_rows)
ver_d = sum(r['evidence_label'] == 'VERIFIED' for r in dis_rows)
assert (prop_d, ver_d) == (781, 33), f'Evidence label mismatch: {(prop_d, ver_d)}'

# 7. Excluded private files must be absent; privacy, secrets & link check
assert not Path('Team_Responsibilities.docx').exists(), 'Private Team_Responsibilities.docx must NOT be in public repo'
assert not Path('Paper_Source_Archived').exists(), 'Superseded Paper_Source_Archived must NOT be in public repo'

sids_re = re.compile(r'\b241' + r'00(?:0433|1767|0287|1867|1872)\b')
secret_res = [
    re.compile(r'\b' + 'sk' + r'-[A-Za-z0-9_-]{20,}\b'),
    re.compile(r'\b(?:gh' + r'p|gh' + r'o|gh' + r'u|gh' + r's|gh' + r'r)_[A-Za-z0-9]{20,}\b'),
    re.compile(r'\bAI' + r'za[0-9A-Za-z_-]{30,}\b'),
]
win_path_re = re.compile(r'(?i)(?:c:\\users\\' + r'bahaa|e:\\projects\\' + r'organization)')
tok_placeholder = 'INSERT' + '_'

for p in Path('.').rglob('*'):
    if not p.is_file() or '.git' in p.parts:
        continue
    if p.suffix.lower() in {'.md', '.tex', '.bib', '.txt', '.py', '.csv', '.json', '.cff', '.yml', '.yaml', '.html', '.ps1', '.java'}:
        txt = p.read_text(encoding='utf-8', errors='ignore')
        assert not sids_re.search(txt), f'Student ID found in {p}'
        assert not win_path_re.search(txt), f'Personal Windows path found in {p}'
        assert tok_placeholder not in txt, f'Placeholder token found in {p}'
        for sr in secret_res:
            assert not sr.search(txt), f'Potential secret/token found in {p}'

# Check relative links in core Markdown docs
for md_file in ['README.md', 'START_HERE.md', 'REPRODUCIBILITY.md', 'paper/README.md', 'video/README.md']:
    md_path = Path(md_file)
    base = md_path.parent
    content = md_path.read_text(encoding='utf-8')
    # Handle both [text](path) and [text](<path with spaces>)
    for m in re.finditer(r'\]\((<[^>]+>|[^)\s]+)\)', content):
        raw_t = m.group(1).strip()
        if raw_t.startswith('<') and raw_t.endswith('>'):
            raw_t = raw_t[1:-1]
        if raw_t.startswith(('http://', 'https://', '#', 'mailto:')):
            continue
        target = urllib.parse.unquote(raw_t.split('#')[0])
        assert (base / target).exists(), f'Broken link in {md_file}: {raw_t} -> {base / target}'

print('PASS: verify.py (archive & structure checks only; no MARS or QtSpim executed)')
print(f'  SHA-256 manifest entries verified : {checked}')
print(f'  Paper PDF                         : 6 US Letter pages, 5 authors in order, 18 references')
print(f'  Workbook                          : 18 sheets, 8 charts, 0 external links, 0 errors, 2,400 unique slots')
print(f'  Presentation                      : 10 slides, 10 speaker notes')
print(f'  Dataset                           : 2,400 planned, 2,398 received, 2,247 extracted, 2,140 assembled, 1,771 O3, 1,581 O3+E8, 1,565 full-267 (900+665), 1,872 unique subjects')
print(f'  Extended QtSpim                   : 204,128 / 205,920 positions, 814 disagreements (734+74+6; 781 proposed, 33 verified)')
print(f'  Privacy & link checks             : PASS (0 student IDs, 0 secrets, 0 personal paths, 0 broken links)')
