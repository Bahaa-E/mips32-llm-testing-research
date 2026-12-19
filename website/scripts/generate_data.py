"""Generate single validated JSON dataset for the static research website from archived CSVs and .s files."""
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
RES = REPO / 'Source_Code/results'
SUBJ = REPO / 'Source_Code/subjects'
EV = REPO / 'Evidence'
OUT = HERE.parent / 'src/data/studyData.json'
OUT.parent.mkdir(parents=True, exist_ok=True)


def read_csv(p):
    with open(p, encoding='utf-8') as f:
        return list(csv.DictReader(f))


def main():
    slots = read_csv(RES / 'slots.csv')
    sum_rows = read_csv(RES / 'summary.csv')
    mxf_rows = read_csv(RES / 'model_x_family.csv')
    comp_rows = {r['group']: r for r in read_csv(RES / 'comparison.csv')}
    fam_rows = read_csv(RES / 'families.csv')
    pref_rows = read_csv(RES / 'prefix.csv')
    mix_rows = read_csv(RES / 'mixtures.csv')
    rob_rows = read_csv(RES / 'robust.csv')
    qt_sum = read_csv(RES / 'qt_summary.csv')
    qt_asym = read_csv(RES / 'qt_asymmetry.csv')
    qt_diff = read_csv(RES / 'qt_differences.csv')
    tax_sum = read_csv(RES / 'bug_taxonomy_summary.csv')
    dm_rows = read_csv(RES / 'delay_model.csv')
    ds_rows = read_csv(RES / 'delay_summary.csv')
    dyn_rows = read_csv(RES / 'dynamic_delay_model.csv')

    full_c = Counter(s['config'] for s in slots if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267)
    api_s = [s for s in slots if not s['config'].startswith('GPT')]

    # Load exact real assembly for Failure Lab examples
    def load_example(slot_id):
        row = next(s for s in slots if s['slot'] == slot_id)
        code = (SUBJ / f"{row['code_sha256']}.s").read_text(encoding='utf-8')
        return {
            'slot': slot_id,
            'task': row['task'],
            'config': row['config'],
            'hash': row['code_sha256'],
            'ordinary': row['ordinary'],
            'targeted': row['targeted'],
            'randomGroupsWrong': int(row['random_groups_wrong']) if row['random_groups_wrong'] else 0,
            'code': code,
        }

    # Build normalized config rows
    labels = {
        'GPT_Light': ('GPT-6.3 Light', 'chat', 'Commercial (closed)', 'UI'),
        'GPT_Medium': ('GPT-6.3 Medium', 'chat', 'Commercial (closed)', 'UI'),
        'GPT_High': ('GPT-6.3 High', 'chat', 'Commercial (closed)', 'UI'),
        'Gemini': ('Gemini 3.1 Flash Lite', 'api', 'Commercial (closed)', '4,096'),
        'Cohere': ('Cohere Command A', 'api', 'Open (CC-BY-NC 4.0)', '4,096'),
        'Q4096': ('Qwen4 Thinking 4096', 'api', 'Open (Apache 2.0)', '4,096'),
        'Q8192': ('Qwen4 Thinking 8192', 'api', 'Open (Apache 2.0)', '8,192'),
        'Qoff': ('Qwen4 No Thinking 8192', 'api', 'Open (Apache 2.0)', '8,192'),
    }
    configs = []
    for r in sum_rows:
        c = r['config']
        if c not in labels:
            continue
        name, track, license_info, tok = labels[c]
        configs.append({
            'id': c,
            'name': name,
            'track': track,
            'license': license_info,
            'maxTokens': tok,
            'planned': int(r['planned']),
            'available': int(r['available']),
            'nonempty': int(r['nonempty']),
            'extracted': int(r['extracted']),
            'assembled': int(r['assembled']),
            'o3Pass': int(r['ordinary_pass']),
            'o3e8Pass': int(r['all11_pass']),
            'paired': int(r['paired']),
            'full267Pass': int(full_c[c]),
            'targetWrong': int(r['target_wrong']),
            'randomMean': round(float(r['random_mean']), 4),
        })

    # Funnel totals
    funnel = [
        {'stage': 'Planned', 'chat': 900, 'api': 1500, 'total': 2400},
        {'stage': 'Received', 'chat': 900, 'api': sum(1 for s in api_s if s['status'] != 'uncertain'), 'total': 2398},
        {'stage': 'Non-empty', 'chat': 900, 'api': sum(1 for s in api_s if s['bytes'] and int(s['bytes']) > 0), 'total': 2288},
        {'stage': 'Extracted', 'chat': 900, 'api': sum(1 for s in api_s if s['code_sha256']), 'total': 2247},
        {'stage': 'Assembled', 'chat': 900, 'api': sum(1 for s in api_s if s['MARS'] == 'assembled'), 'total': 2140},
        {'stage': 'O3 Pass', 'chat': 900, 'api': sum(1 for s in api_s if s['ordinary'] == 'PPP'), 'total': 1771},
        {'stage': 'O3+E8 Pass', 'chat': 900, 'api': sum(1 for s in api_s if s['ordinary'] + s['targeted'] == 'P' * 11), 'total': 1581},
        {'stage': 'All 267 Pass', 'chat': 900, 'api': sum(1 for s in api_s if s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267), 'total': 1565},
    ]

    # Model x Family lookup
    mxf_out = [
        {
            'config': r['config'],
            'family': r['family'],
            'planned': int(r['planned']),
            'o3Pct': float(r['pass1_o3_pct']),
            'o3e8Pct': float(r['pass1_o3_e8_pct']),
            'fullPct': float(r['pass1_full267_pct']),
            'fullCount': int(r['full267_pass']),
        }
        for r in mxf_rows
    ]

    # Post-hoc derived difficulty tiers
    api_cfgs = {'Gemini', 'Cohere', 'Q4096', 'Q8192', 'Qoff'}
    dm_map = {r['task']: int(r['effective_static_instr']) for r in dm_rows}
    t_full = defaultdict(int)
    for s in slots:
        if s['config'] in api_cfgs and s['ordinary'] + s['targeted'] + s['random'] == 'P' * 267:
            t_full[s['task']] += 1
    ranked = sorted(dm_map.keys(), key=lambda t: (-t_full[t] / 50.0, dm_map[t], t))
    tiers = []
    for idx, label in [(0, 'Easy'), (10, 'Medium'), (20, 'Hard')]:
        ts = sorted(ranked[idx:idx + 10])
        mean_ref = round(sum(dm_map[t] for t in ts) / 10.0, 1)
        api_p = sum(t_full[t] for t in ts)
        tiers.append({'tier': label, 'tasks': ts, 'meanRefInstr': mean_ref, 'apiPass': api_p, 'apiPlanned': 500, 'apiPct': round(100 * api_p / 500, 1)})

    # Taxonomy + RCA cross-check of 70 trapping slots
    taxonomy = [
        {
            'name': r['bug_class'].replace(' (wrong word)', '').replace('Exception (trapping add/sub/neg)', 'Trapping add/sub/neg'),
            'count': int(r['count']),
            'pct': float(r['pct_of_682']),
            'example': r['example_slot'],
            'note': r['note'],
        }
        for r in tax_sum if int(r['count']) > 0
    ]
    taxonomy.sort(key=lambda x: x['count'], reverse=True)

    # Delay family summary
    by_f = defaultdict(list)
    for r in dm_rows:
        by_f[r['family']].append(float(r['static_body_ns']))
    delay_families = [
        {'family': fk, 'meanNs': round(sum(by_f[fk]) / len(by_f[fk]), 2), 'minNs': round(min(by_f[fk]), 2), 'maxNs': round(max(by_f[fk]), 2)}
        for fk in ['A', 'L', 'V', 'P', 'R']
    ]

    api_comp = comp_rows['API']
    qt_tot = next(r for r in qt_sum if r['model'] == 'Total')

    data = {
        'meta': {
            'title': 'Beyond Basic Testing',
            'subtitle': 'Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code',
            'course': 'ECE342 · Computer Organization · Fall 2026',
            'repoUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research',
            'releaseUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/releases/tag/v1.0.1',
            'paperUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/blob/main/MIPS_IEEE_Paper.pdf',
            'workbookUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/blob/main/MIPS_Results.xlsx',
            'slidesPdfUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/blob/main/MIPS_Presentation.pdf',
            'slidesPptxUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/blob/main/MIPS_Presentation.pptx',
            'videoUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/blob/main/docs/video/MIPS_Experiment_Walkthrough.mp4',
            'captionsUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/blob/main/docs/video/captions.srt',
            'reproZipUrl': 'https://github.com/Bahaa-E/mips32-llm-testing-research/releases/download/v1.0.1/mips32-llm-testing-research-v1.0.1-reproducibility.zip',
        },
        'counters': {
            'planned': 2400,
            'tasks': 30,
            'configs': 8,
            'extracted': 2247,
            'assembled': 2140,
            'ordinaryPass': 1771,
            'fullPass': 1565,
            'refPositions': 8010,
        },
        'exclusions': {
            'uncertain': 2,
            'lengthStops': 141,
            'emptyOverlap': 110,
            'ambiguousFences': 6,
            'invalidFences': 4,
            'assemblyRejects': 107,
        },
        'configs': configs,
        'funnel': funnel,
        'modelByFamily': mxf_out,
        'derivedTiers': tiers,
        'equalBudget': {
            'eligible': int(api_comp['n']),
            'targeted': int(api_comp['target']),
            'randomMean': round(float(api_comp['random_mean']), 5),
            'targetedPct': round(float(api_comp['target_pct']), 2),
            'randomPct': round(float(api_comp['random_pct']), 2),
            'gapPp': round(float(api_comp['gap_pp']), 2),
            'ciLow': round(float(api_comp['lower']), 2),
            'ciHigh': round(float(api_comp['upper']), 2),
            'o3ToE8Losses': 190,
            'o3ToE8WrongWord': 96,
            'o3ToE8Exception': 76,
            'o3ToE8Limit': 18,
            'randomOnlyFailures': 16,
            'byFamily': [
                {'family': r['config'], 'eligible': int(r['paired']), 'targeted': int(r['target_wrong']), 'randomMean': round(float(r['random_mean']), 2)}
                for r in fam_rows
            ],
            'prefixes': [
                {'budget': int(r['budget']), 'targeted': int(r['target']), 'randomMean': round(float(r['random_mean']), 2)}
                for r in pref_rows
            ],
            'mixtures': [
                {'targeted': int(r['targeted']), 'random': int(r['random']), 'expected': round(float(r['expected']), 2), 'percent': round(float(r['percent']), 2)}
                for r in mix_rows
            ],
            'sensitivity': [
                {'label': 'API Primary', 'n': int(api_comp['n']), 'gap': round(float(api_comp['gap_pp']), 2), 'low': round(float(api_comp['lower']), 2), 'high': round(float(api_comp['upper']), 2), 'primary': True}
            ] + [
                {'label': r['analysis'], 'n': int(r['n']), 'gap': round(float(r['gap']), 2), 'low': round(float(r['low']), 2), 'high': round(float(r['high']), 2), 'primary': False}
                for r in rob_rows
            ],
        },
        'qtspim': {
            'controlsPassed': 30,
            'uniquePrograms': 1248,
            'slots': int(qt_tot['slots']),
            'passCount': int(qt_tot['pass']),
            'failedCount': int(qt_tot['failed_test']),
            'parseErrorCount': int(qt_tot['parse_error']),
            'runtimeErrorCount': int(qt_tot['runtime_error']),
            'timedOutCount': int(qt_tot['timed_out']),
            'comparable': 1144,
            'exactMatches': int(qt_tot['match']),
            'sharedPassMatches': 843,
            'sharedFailMatches': 294,
            'differences': int(qt_tot['difference']),
            'uncompared': int(qt_tot['uncompared']),
            'agreementPct': 99.39,
            'parseAsymmetryTotal': 46,
            'parseMarsOnly': 28,
            'parseQtOnly': 18,
            'crossTab': [
                {'qt': r['qtspim_status'], 'mars': r['mars_category'], 'comp': r['comparison'], 'unique': int(r['unique_programs']), 'slots': int(r['api_slots']), 'note': r['interpretation']}
                for r in qt_asym
            ],
            'discrepancies': [
                {'slot': r['slot'], 'file': r['file'], 'qt': r['QtSpim'], 'mars': r['MARS'], 'expected': r['expected'], 'hash': r['hash'][:12],
                 'cause': 'Uninitialized stack byte read via lb' if 'L2_R04' in r['slot'] else 'Out-of-bounds array read (undefined memory)'}
                for r in qt_diff
            ],
        },
        'taxonomy': {
            'total': 682,
            'audited': 29,
            'unresolved': 0,
            'secondaryTags': 311,
            'syscallsFound': 0,
            'byteLoadsFound': 1,
            'classes': taxonomy,
            'rca70Breakdown': [
                {'cause': 'Arithmetic overflow (add/addi/sub/neg)', 'slots': 57, 'example': 'Cohere_A1_R01, Cohere_L3_R08'},
                {'cause': 'Runtime misaligned word access', 'slots': 6, 'example': 'Cohere_V1_R06, Qoff_R3_R01'},
                {'cause': 'Other invalid/out-of-range pointer', 'slots': 3, 'example': 'Qoff_V2_R01/R09, Q8192_R3_R06'},
                {'cause': 'Stack underflow/overflow/offset', 'slots': 4, 'example': 'Cohere_V6_R08, Qoff_P5_R02/R03/R10'},
            ],
        },
        'delay': {
            'clockPs': 800,
            'freqGhz': 1.25,
            'stages': [
                {'name': 'IF', 'label': 'Instruction Memory', 'ps': 200},
                {'name': 'ID', 'label': 'Register Read', 'ps': 100},
                {'name': 'EX', 'label': 'ALU Operation', 'ps': 200},
                {'name': 'MEM', 'label': 'Data Memory', 'ps': 200},
                {'name': 'WB', 'label': 'Register Write', 'ps': 100},
            ],
            'families': delay_families,
            'passers': [
                {'config': r['config'].replace('_', ' '), 'n': int(r['full_pass_n']), 'meanInstr': float(r['mean_eff_instr']), 'meanNs': float(r['mean_static_ns'])}
                for r in ds_rows
            ],
            'dynamic': [
                {'task': r['task'], 'input': r['input_case'], 'dynInstr': int(r['dynamic_instr']), 'oneCycNs': float(r['single_cycle_ns_800ps']), 'mult32Ns': float(r['multicycle_div32_ns'])}
                for r in dyn_rows
            ],
        },
        'failureLab': [
            load_example('Q8192_L3_R01'),
            load_example('Q8192_R3_R08'),
        ],
        'team': [
            {'name': 'Bahaa Eldin Mohamed', 'role': 'Project coordination and paper writing.'},
            {'name': 'Mazen Mohammed', 'role': 'MIPS tasks and test inputs.'},
            {'name': 'Hazem Ayman', 'role': 'AI generation and Python automation.'},
            {'name': 'Ahmed Essam', 'role': 'MARS and QtSpim testing.'},
            {'name': 'Mohamed Tarek', 'role': 'Results analysis and figures.'},
        ],
    }

    OUT.write_text(json.dumps(data, indent=2), encoding='utf-8', newline='\n')
    print(f'Wrote {OUT} ({OUT.stat().st_size:,} bytes)')


if __name__ == '__main__':
    main()
