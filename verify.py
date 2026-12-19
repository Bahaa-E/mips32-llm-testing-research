"""Verify published ECE342 Project 5 repository: checksums, paper, figures, workbook, slides, CSVs, and privacy."""
import csv
import hashlib
import os
import re
import sys
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path
from pypdf import PdfReader

os.chdir(Path(__file__).resolve().parent)
if not __debug__:
    sys.exit('Run with Python assertions enabled')

# 1. SHA-256 manifest verification (SHA256SUMS.txt excludes itself)
manifest = Path('SHA256SUMS.txt').read_text(encoding='utf-8').splitlines()
checked = 0
for line in manifest:
    if not line.strip():
        continue
    h, n = line.split('  ', 1)
    p = Path(n)
    assert p.exists(), f'Missing file: {n}'
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    assert got == h, f'Hash mismatch: {n} ({got} != {h})'
    checked += 1

# 2. Paper PDF, vector PDFs, and 10 PNG+SVG docs figures
for pdf_rel in ['MIPS_IEEE_Paper.pdf', 'Paper_Source/main.pdf']:
    p = Path(pdf_rel)
    assert p.exists(), f'Missing {pdf_rel}'
    pages = len(PdfReader(str(p)).pages)
    assert pages == 5, f'Expected 5 pages for {pdf_rel}, got {pages}'

for fig in ['rates', 'heatmap', 'difference', 'budget', 'taxonomy', 'path', 'delay']:
    assert Path(f'Paper_Source/{fig}.pdf').exists(), f'Missing Paper_Source/{fig}.pdf'

doc_figs = [
    '01_collection_funnel', '02_extraction_assembly_by_config', '03_ordinary_vs_targeted_pass1',
    '04_model_x_family_heatmap', '05_targeted_vs_random_detection', '06_detection_by_budget',
    '07_bootstrap_ci_sensitivity', '08_mars_vs_qtspim', '09_error_category_distribution',
    '10_delay_model_summary',
]
for df in doc_figs:
    assert Path(f'docs/figures/{df}.png').exists() and Path(f'docs/figures/{df}.svg').exists(), f'Missing docs figure {df}'

for anim in ['hero-banner.svg', 'workflow-animated.svg', 'l3-failure-demo.svg']:
    assert Path(f'docs/assets/{anim}').exists(), f'Missing animated SVG {anim}'

# 3. MIPS_Results.xlsx (13 sheets, >=350 live formulas, 0 errors)
required_sheets = ['Summary', 'Model_x_Family', 'Funnel', 'Equal_Budget', 'Sensitivity',
                   'QtSpim_vs_MARS', 'Bug_Taxonomy', 'Delay_Model', 'Reproducibility']
with zipfile.ZipFile('MIPS_Results.xlsx') as z:
    assert z.testzip() is None, 'Corrupt XLSX zip'
    wb_xml = z.read('xl/workbook.xml').decode('utf-8')
    sheet_names = re.findall(r'<sheet\b[^>]*name="([^"]+)"', wb_xml)
    assert len(sheet_names) == 13, f'Expected 13 sheets, got {len(sheet_names)}'
    for req in required_sheets:
        assert req in sheet_names, f'Missing required sheet: {req}'
    formula_count = 0
    for path in z.namelist():
        if re.fullmatch(r'xl/worksheets/sheet\d+\.xml', path):
            root = ET.fromstring(z.read(path))
            assert not root.findall('.//{*}c[@t="e"]'), f'Error cell in {path}'
            formula_count += len(root.findall('.//{*}f'))
    assert formula_count >= 350, f'Expected >=350 formulas, got {formula_count}'

# 4. Presentation (10 slides + speaker notes)
with zipfile.ZipFile('MIPS_Presentation.pptx') as z:
    assert z.testzip() is None
    slides = [n for n in z.namelist() if re.fullmatch(r'ppt/slides/slide\d+\.xml', n)]
    notes = [n for n in z.namelist() if re.fullmatch(r'ppt/notesSlides/notesSlide\d+\.xml', n)]
    assert len(slides) == 10 and len(notes) == 10, f'Expected 10 slides/notes, got {len(slides)}/{len(notes)}'

# 5. Raw CSV, QtSpim, and 682-slot taxonomy invariants
read = lambda name: list(csv.DictReader(open('Source_Code/results/' + name + '.csv', encoding='utf-8')))
slots = read('slots')
assert len(slots) == len({r['slot'] for r in slots}) == 2400
for x in slots:
    if x['code_sha256']:
        p = Path('Source_Code/subjects/' + x['code_sha256'] + '.s')
        assert hashlib.sha256(p.read_bytes()).hexdigest() == x['code_sha256'], x['slot']
assert sum(x['MARS'] == 'assembled' for x in slots) == 2140
assert sum(x['ordinary'] == 'PPP' for x in slots) == 1771
assert sum(x['ordinary'] + x['targeted'] == 'P' * 11 for x in slots) == 1581
assert sum(x['ordinary'] + x['targeted'] + x['random'] == 'P' * 267 for x in slots) == 1565
paired = [x for x in slots if not x['config'].startswith('GPT') and x['ordinary'] == 'PPP' and len(x['random']) == 256 and set(x['targeted'] + x['random']) <= set('PW')]
assert len(paired) == 771 and sum('W' in x['targeted'] for x in paired) == 95
assert sum('W' in x['random'][i:i+8] for x in paired for i in range(0, 256, 8)) / 32 == 85.59375

qt = read('qt_api')
assert len(qt) == 1347 and len(read('qt_controls')) == 30
assert [sum(r['comparison'] == c for r in qt) for c in ['match', 'difference', 'uncompared']] == [1137, 7, 203]
assert sum(r['status'] == 'failed_test' and r['comparison'] == 'match' for r in qt) == 294

bt_led = list(csv.DictReader(open('Evidence/Bug_Taxonomy.csv', encoding='utf-8')))
assert len(bt_led) == 682
assert sum(r['classification_basis'] == 'verified_source_audit' for r in bt_led) == 29
assert sum(r['bug_class'] == 'Runtime exception (unresolved cause)' for r in bt_led) == 0
assert sum(bool(r['secondary_bug_class'] and r['secondary_bug_class'].lower() != 'none') for r in bt_led) == 311
assert sum(int(r['count']) for r in read('bug_taxonomy_summary')) == 682
assert len(read('delay_model')) == 30
assert len(read('dynamic_delay_model')) == 9

# 6. Privacy quick check (0 student IDs, 0 unresolved template tokens)
sid_re = re.compile(r'24100(?:0433|1767|0287|1867|1872)')
tok = 'INSERT' + '_'
for p in Path('.').rglob('*'):
    if not p.is_file() or '.git' in p.parts:
        continue
    if p.suffix.lower() in {'.md', '.tex', '.bib', '.txt', '.py', '.cff', '.yml', '.yaml', '.html'}:
        txt = p.read_text(encoding='utf-8', errors='ignore')
        assert not sid_re.search(txt), f'Student ID in {p}'
        assert tok not in txt, f'Unresolved placeholder token in {p}'

print(f'PASS: paper (5 pages), 7 vector PDFs, 10 PNG+SVG docs figs, XLSX ({len(sheet_names)} sheets, {formula_count} formulas), PPTX (10 slides + notes)')
print('PASS: 682-slot Bug_Taxonomy.csv (29 audited, 0 unresolved exc., 311 secondary tags)')
print(f'PASS: {checked} SHA-256 hashes verified, 2400 slots, {len(qt)} QtSpim API rows, privacy check clean')
