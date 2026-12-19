import json,csv,pathlib,os
os.chdir(pathlib.Path(__file__).resolve().parent)
def val(s):
 if not s:return None
 try:return float(s) if '.' in s else int(s)
 except:return s
def data(n):
 return [[val(s) for s in r] for r in csv.reader(open('results/'+n+'.csv'))]
table={'Overview':data('summary'),'Guide':[['Field','Interpretation'],['Question','Which eight inputs expose more wrong words after three ordinary examples pass?'],['GPT','Light, Medium and High designate ten shared chats each. Native results were matched by SHA-256.'],['API','Gemini and Cohere each use 4096 tokens. Q4096 and Q8192 enable thinking. Qoff uses 8192 without thinking.'],['Denominators','Planned includes uncertain requests. Nonempty includes partial outputs. Code requires successful extraction.'],['Ordinary','PPP means three expected words with zero state masks. All 11 adds eight targeted positions.'],['Paired','Requires PPP and 264 clean returns. Wrong words are allowed. Random mean sums per-slot group fractions.'],['Position key','O1–3, E1–8, then random draws 0–31 in groups of eight. Use the task and position in Fixtures.'],['Codes','P = pass, W = wrong word, M = nonzero state mask, X = exception, L = step limit, T = missing output.'],['Missing data','Blank = not observed. QtSpim covers ordinary cases for all extracted sources. See Source_Code for the original evidence.'],['Single cycle','Load path in ps: 200 fetch + 100 register read + 200 ALU + 200 memory + 100 write-back = 800 ps.'],['Sources','Source_Code/results/slots.csv, mars.tsv, gpt63.csv.xz and benchmark/fixtures.json. See README.md.']]}
for k,n in [('Detection','comparison'),('By_task','by_task'),('API_families','families'),('Outcomes','outcomes'),('Full_suite','coverage'),('Budgets','prefix'),('Mix','mixtures'),('Omit_task','omit_task'),('Slots','slots'),('CLI_check','cli'),('Assembly','assembly_errors')]:table[k]=data(n)
table['Fixtures']=[['Task','Position','Suite','Arguments','Expected word']]
for t,b in json.load(open('benchmark/fixtures.json')).items():
 for i,x in enumerate(b['O']+b['E']+sum(b['R'],[])):
  table['Fixtures'].append([t,i+1,'O' if i<3 else 'E' if i<11 else 'R'+str((i-11)//8),json.dumps(x['args']),x['word']])
table['Overview'][0]=['Condition','Planned','Assembled','Received','Nonempty','Extracted','Ordinary','All 11','Paired','Targeted','Random mean']
table['Format']=[['Configuration','Plain probe','Plain and 11','All 11','Difference']]
raw=list(csv.DictReader(open('results/slots.csv')))
for k in sorted(set(x['config'] for x in raw)):
 b=[x for x in raw if x['config']==k]
 plain=[x for x in b if x['plain_probe']=='True']
 hits=lambda m:sum(x['ordinary']+x['targeted']=='P'*11 for x in m)
 table['Format'].append([k,len(plain),hits(plain),hits(b),hits(b)-hits(plain)])
table['MARS_values']=[['Source key','Stage','Observed output in fixture order']]
for s in open('results/mars.tsv'):
 key,st,v=s.rstrip().split('\t');table['MARS_values'].append([key,st,v])
table['Guide']+= [['MARS_values','API and reference rows use task_hash and task_control. OK rows list signed word and mask pairs, or X/L/T.'],['GPT values','Every GPT return equals its Fixtures expected word with mask 0. Individual records are in gpt63.csv.xz.'],['Format','Plain probe means an unfenced source starting at probe after blank lines and comments.'],['Full_suite','Target_any and random_any count additional detections among O3 passers, including limits and exceptions.'],['Mix','Expected detections when uniformly selecting subsets from each suite without replacement.'],['Outcomes','Priority after assembly is limit, exception, nonzero mask, wrong word, ordinary pass.'],['CLI_check','Position 12 for Q8192_R3_R08 was checked twice. There are 439 checks at 438 distinct slot positions.']]
for k,n in [("Qt_summary","qt_summary"),("Qt_API","qt_api"),("Qt_controls","qt_controls"),("Qt_differences","qt_differences")]:table[k]=data(n)
table["Guide"] += [["Qt_API","Three ordinary cases per extracted API answer. Each QtSpim pair is an unsigned word and a state mask."],["Comparison","Match requires identical words and masks, even when incorrect. Uncompared means either output triple was unavailable."]]
for k,n in [('Sensitivity','robust'),('Test_bank','bank'),('Held_out','heldout'),('Structure','structure'),('Static_code','static')]:table[k]=data(n)
table['Guide'] += [['Sensitivity','Post hoc task bootstrap intervals in percentage points. Each analysis changes one aspect of the primary comparison.'],['Test_bank','Distinct expected words in O3, random positions also targeted, retained groups and paired API counts.'],['Held_out','Choose k targeted positions using the other 29 tasks. Sum held-out expectations across tasks.'],['Structure','Per-slot means for complete passers. Unique counts use exact extracted source hashes.'],['Static_code','Source counts include pseudo-instructions and explicit nops. Transfer counts branch and jump mnemonics.']]
json.dump(table,open('workbook.json','w'))
