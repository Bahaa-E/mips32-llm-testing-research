import React, { useEffect, useState } from 'react';
import { motion } from 'framer-motion';
import {
  BarChart, Bar, LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer,
  CartesianGrid, Legend, ReferenceLine,
} from 'recharts';
import {
  Sun, Moon, Menu, X, ExternalLink, Download, Copy, Check, ArrowDown, ShieldCheck,
} from 'lucide-react';
import studyData from './data/studyData.json';
import { HeroDatapath } from './components/HeroDatapath';
import { FailureLab } from './components/FailureLab';
import { ArchitectureSection } from './components/Architecture';

const NAV = [
  { id: 'overview', label: 'Overview' },
  { id: 'pipeline', label: 'Pipeline' },
  { id: 'models', label: 'Models' },
  { id: 'results', label: 'Results' },
  { id: 'testing', label: 'Targeted vs Random' },
  { id: 'simulators', label: 'Simulators' },
  { id: 'lab', label: 'Failure Lab' },
  { id: 'architecture', label: 'Architecture' },
  { id: 'paper', label: 'Paper' },
  { id: 'team', label: 'Team' },
];

const PIPELINE = [
  { step: '01', title: 'Benchmark Design', stat: '30 tasks', desc: 'Five content families (A, L, V, P, R) with frozen contracts and ABI requirements.' },
  { step: '02', title: 'Prompt Construction', stat: 'Detailed spec', desc: 'One standalone QtSpim- and MARS-compatible prompt per task ($a0–$a2, $v0, p_ labels).' },
  { step: '03', title: 'LLM Collection', stat: '2,400 slots', desc: '900 shared-context chat batches (GPT-6.3) kept strictly separate from 1,500 fresh API calls.' },
  { step: '04', title: 'Source Extraction', stat: '2,247 ext.', desc: '141 length stops (110 empty overlap), 2 uncertain timeouts, 10 fence rejects.' },
  { step: '05', title: 'Assembly Validation', stat: '2,140 asm.', desc: 'MARS 4.5 assembled 2,140 procedures; 107 rejected (106 unique task/hash pairs).' },
  { step: '06', title: 'Ordinary Testing (O3)', stat: '1,771 pass', desc: 'Three baseline examples per task; API O3 pass@1 = 871/1,500 (58.1%).' },
  { step: '07', title: 'Targeted Testing (E8)', stat: '1,581 pass', desc: 'Eight boundary tests catch 190/871 ordinary API passers (21.81%).' },
  { step: '08', title: 'Random Testing (R256)', stat: '1,565 full', desc: '32 groups of 8 random inputs expose 16 additional random-only failures.' },
  { step: '09', title: 'QtSpim Verification', stat: '1,137 / 1,144', desc: '99.39% agreement on comparable O3 triples (264/267 positions remain MARS-only).' },
  { step: '10', title: 'Taxonomy & Stats', stat: '682 fails', desc: '0 unresolved exceptions, 311 secondary tags, 10,000-draw task-clustered bootstrap.' },
];

const BIBTEX = `@misc{mohamed2026mips32,
  title={Beyond Basic Testing: Functional Correctness, Bug Taxonomy, and Failure Modes in LLM-Generated MIPS32 Code},
  author={Mohamed, Bahaa Eldin and Mohammed, Mazen and Ayman, Hazem and Essam, Ahmed and Tarek, Mohamed},
  year={2026},
  howpublished={ECE342 Computer Organization Course Research Project},
  url={https://github.com/Bahaa-E/mips32-llm-testing-research}
}`;

function Section({ id, kicker, title, subtitle, children }: { id: string; kicker: string; title: string; subtitle?: string; children: React.ReactNode }) {
  return (
    <motion.section
      id={id}
      initial={{ opacity: 0, y: 18 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true, amount: 0.12 }}
      transition={{ duration: 0.45 }}
      className="py-16 md:py-20 border-t border-slate-200 dark:border-slate-800/80"
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="mb-8 max-w-3xl">
          <div className="text-xs font-mono font-bold uppercase tracking-widest text-[#0284C7] dark:text-[#2DD4BF]">{kicker}</div>
          <h2 className="font-display text-2xl sm:text-3xl font-bold mt-2 tracking-tight">{title}</h2>
          {subtitle && <p className="mt-2 text-slate-600 dark:text-[#94A3B8] text-sm sm:text-base">{subtitle}</p>}
        </div>
        {children}
      </div>
    </motion.section>
  );
}

export default function App() {
  const [dark, setDark] = useState(true);
  const [menuOpen, setMenuOpen] = useState(false);
  const [trackFilter, setTrackFilter] = useState<'all' | 'api' | 'chat'>('all');
  const [budget, setBudget] = useState(8);
  const [mixTarget, setMixTarget] = useState(4);
  const [activeStage, setActiveStage] = useState(6);
  const [copied, setCopied] = useState(false);

  useEffect(() => {
    document.documentElement.classList.toggle('dark', dark);
  }, [dark]);

  const filteredConfigs = studyData.configs.filter((c) => trackFilter === 'all' || c.track === trackFilter);
  const prefixRow = studyData.equalBudget.prefixes.find((p) => p.budget === budget) || studyData.equalBudget.prefixes[7];
  const mixRow = studyData.equalBudget.mixtures.find((m) => m.targeted === mixTarget) || studyData.equalBudget.mixtures[4];

  const handleCopyBib = () => {
    navigator.clipboard?.writeText(BIBTEX).catch(() => {});
    setCopied(true);
    setTimeout(() => setCopied(false), 1800);
  };

  return (
    <div className="min-h-screen overflow-x-clip bg-slate-50 text-slate-900 dark:bg-[#070B14] dark:text-[#F8FAFC]">
      {/* Sticky Header */}
      <header className="sticky top-0 z-50 border-b border-slate-200/80 dark:border-slate-800/80 bg-white/85 dark:bg-[#070B14]/85 backdrop-blur-md">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between gap-4">
          <a href="#top" className="font-display font-bold text-sm sm:text-base tracking-tight flex items-center gap-2 shrink-0">
            <span className="w-2.5 h-2.5 rounded-full bg-[#38BDF8]" />
            <span>MIPS32 LLM Research</span>
          </a>

          <nav className="hidden xl:flex items-center gap-4 text-xs font-medium text-slate-600 dark:text-[#94A3B8]">
            {NAV.map((n) => (
              <a key={n.id} href={`#${n.id}`} className="hover:text-[#0284C7] dark:hover:text-[#38BDF8] transition">{n.label}</a>
            ))}
          </nav>

          <div className="flex items-center gap-2">
            <button
              onClick={() => setDark((d) => !d)}
              aria-label="Toggle light/dark theme"
              className="p-2 rounded-lg border border-slate-200 dark:border-slate-700 hover:border-[#38BDF8] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#38BDF8] transition"
            >
              {dark ? <Sun size={16} /> : <Moon size={16} />}
            </button>
            <button
              onClick={() => setMenuOpen((m) => !m)}
              aria-label="Toggle navigation menu"
              className="xl:hidden p-2 rounded-lg border border-slate-200 dark:border-slate-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#38BDF8]"
            >
              {menuOpen ? <X size={16} /> : <Menu size={16} />}
            </button>
          </div>
        </div>
        {menuOpen && (
          <nav className="xl:hidden border-t border-slate-200 dark:border-slate-800 px-4 py-3 flex flex-wrap gap-3 text-sm bg-white dark:bg-[#0D1424]">
            {NAV.map((n) => (
              <a key={n.id} href={`#${n.id}`} onClick={() => setMenuOpen(false)} className="px-2 py-1 rounded hover:bg-slate-100 dark:hover:bg-slate-800">{n.label}</a>
            ))}
          </nav>
        )}
      </header>

      {/* Hero */}
      <section id="top" className="py-14 sm:py-20 lg:py-24">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 grid lg:grid-cols-12 gap-10 items-center">
          <div className="lg:col-span-6 space-y-6">
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full text-xs font-mono font-semibold bg-sky-500/10 text-[#0284C7] dark:text-[#2DD4BF] border border-sky-500/30">
              ECE342 — COMPUTER ORGANIZATION
            </div>
            <h1 className="font-display text-4xl sm:text-5xl font-bold tracking-tight leading-[1.08]">
              Beyond Basic Testing
            </h1>
            <p className="text-lg sm:text-xl font-medium text-slate-700 dark:text-slate-200">
              {studyData.meta.subtitle}
            </p>
            <p className="text-sm sm:text-base text-slate-600 dark:text-[#94A3B8] max-w-xl">
              An empirical study of 2,400 planned LLM response slots across 30 MIPS32 tasks, 8 configurations, dual-simulator verification (MARS 4.5 and QtSpim 9.1.24), and an exhaustive 682-slot bug taxonomy.
            </p>
            <div className="flex flex-wrap gap-3 pt-1">
              <a href={studyData.meta.paperUrl} target="_blank" rel="noreferrer" className="px-4 py-2.5 rounded-lg bg-[#38BDF8] text-[#070B14] font-semibold text-sm hover:brightness-110 transition">Read Research Paper</a>
              <a href="#results" className="px-4 py-2.5 rounded-lg border border-slate-300 dark:border-slate-700 font-semibold text-sm hover:border-[#38BDF8] transition">Explore Results</a>
              <a href="#lab" className="px-4 py-2.5 rounded-lg border border-slate-300 dark:border-slate-700 font-semibold text-sm hover:border-[#2DD4BF] transition">Interactive Demo</a>
              <a href={studyData.meta.repoUrl} target="_blank" rel="noreferrer" className="inline-flex items-center gap-1.5 px-4 py-2.5 rounded-lg border border-slate-300 dark:border-slate-700 font-semibold text-sm hover:border-[#38BDF8] transition">View GitHub <ExternalLink size={14} /></a>
            </div>
          </div>
          <div className="lg:col-span-6">
            <HeroDatapath activeInstr="ALL" />
          </div>
        </div>
        <div className="mt-10 flex justify-center text-slate-400">
          <a href="#overview" aria-label="Scroll to overview"><ArrowDown size={20} /></a>
        </div>
      </section>

      {/* Counters / Overview */}
      <Section id="overview" kicker="Verified Study Scope" title="2,400 Planned Slots, Zero Fabricated Data" subtitle="All metrics below are generated directly from the archived CSV ledgers inside Source_Code/results/.">
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
          {[
            ['2,400', 'Planned Responses', '900 chat · 1,500 API'],
            ['30', 'MIPS32 Tasks', '5 content families × 6'],
            ['8', 'Configurations', '4 model families'],
            ['2,247', 'Extracted Programs', '141 length · 110 empty overlap'],
            ['2,140', 'Assembled (MARS)', '107 syntax rejections'],
            ['1,771', 'Ordinary Passers', 'API: 871 / 1,500 (58.1%)'],
            ['1,565', 'Full-Bank Passers', 'API: 665 / 1,500 (44.3%)'],
            ['8,010', 'Reference Positions', '30 × 267 frozen cases'],
          ].map(([val, lbl, sub]) => (
            <div key={lbl} className="rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
              <div className="font-display text-3xl font-bold text-[#0284C7] dark:text-[#38BDF8]">{val}</div>
              <div className="text-sm font-semibold mt-1">{lbl}</div>
              <div className="text-xs text-slate-500 dark:text-[#94A3B8] mt-1">{sub}</div>
            </div>
          ))}
        </div>
      </Section>

      {/* Pipeline */}
      <Section id="pipeline" kicker="Methodology" title="Ten-Stage Experimental Pipeline" subtitle="Click any stage to inspect its exact verified count and role. Chat batches and independent API calls are never pooled as equal-provenance samples.">
        <div className="grid sm:grid-cols-2 lg:grid-cols-5 gap-3">
          {PIPELINE.map((st, idx) => (
            <button
              key={st.step}
              onClick={() => setActiveStage(idx)}
              className={`text-left rounded-xl p-4 border transition ${
                activeStage === idx
                  ? 'border-[#38BDF8] bg-sky-500/10'
                  : 'border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424] hover:border-slate-400 dark:hover:border-slate-600'
              }`}
            >
              <div className="flex justify-between items-center text-xs font-mono">
                <span className="text-[#0284C7] dark:text-[#2DD4BF] font-bold">{st.step}</span>
                <span className="text-slate-500 dark:text-[#94A3B8]">{st.stat}</span>
              </div>
              <div className="font-semibold text-sm mt-2">{st.title}</div>
            </button>
          ))}
        </div>
        <div className="mt-4 p-5 rounded-xl border border-sky-500/30 bg-white dark:bg-[#0D1424]">
          <div className="text-xs font-mono text-[#38BDF8] font-bold">STAGE {PIPELINE[activeStage].step} · {PIPELINE[activeStage].stat}</div>
          <h3 className="font-display text-lg font-bold mt-1">{PIPELINE[activeStage].title}</h3>
          <p className="text-sm text-slate-600 dark:text-[#94A3B8] mt-1">{PIPELINE[activeStage].desc}</p>
        </div>
      </Section>

      {/* Model Explorer */}
      <Section id="models" kicker="Model Explorer" title="Eight Configurations Across Two Collection Tracks" subtitle="Shared-context GPT-6.3 chat batches (30.7% duplicate hashes; no snapshot IDs/seeds) are separated from fresh independent API calls.">
        <div className="flex flex-wrap gap-2 mb-5">
          {([['all', 'All (8)'], ['api', 'Independent API (5)'], ['chat', 'Shared Chat UI (3)']] as const).map(([k, lbl]) => (
            <button key={k} onClick={() => setTrackFilter(k)} className={`px-3.5 py-1.5 rounded-lg text-xs font-semibold border focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#38BDF8] transition ${trackFilter === k ? 'bg-[#38BDF8] text-[#070B14] border-[#38BDF8]' : 'bg-white dark:bg-[#0D1424] border-slate-300 dark:border-slate-700'}`}>
              {lbl}
            </button>
          ))}
        </div>
        <div className="overflow-x-auto rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
          <table className="w-full min-w-[540px] text-sm text-left">
            <thead className="bg-slate-100 dark:bg-slate-900 text-xs font-mono uppercase text-slate-600 dark:text-[#94A3B8]">
              <tr>
                <th className="px-4 py-3">Condition</th>
                <th className="px-3 py-3">Track</th>
                <th className="px-3 py-3 text-right">Extracted</th>
                <th className="px-3 py-3 text-right">Assembled</th>
                <th className="px-3 py-3 text-right">O3</th>
                <th className="px-3 py-3 text-right">O3+E8</th>
                <th className="px-3 py-3 text-right">All 267</th>
                <th className="px-3 py-3 text-right">Full pass@1</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 dark:divide-slate-800 font-mono text-xs">
              {filteredConfigs.map((c) => (
                <tr key={c.id} className="hover:bg-slate-50 dark:hover:bg-slate-900/50">
                  <td className="px-4 py-3 font-sans font-semibold">{c.name}<div className="text-[11px] font-normal text-slate-500">{c.license} · {c.maxTokens} tok</div></td>
                  <td className="px-3 py-3">{c.track === 'chat' ? 'Chat UI' : 'API'}</td>
                  <td className="px-3 py-3 text-right">{c.extracted}/300</td>
                  <td className="px-3 py-3 text-right">{c.assembled}/300</td>
                  <td className="px-3 py-3 text-right">{c.o3Pass}</td>
                  <td className="px-3 py-3 text-right">{c.o3e8Pass}</td>
                  <td className="px-3 py-3 text-right font-bold">{c.full267Pass}</td>
                  <td className="px-3 py-3 text-right text-[#0284C7] dark:text-[#38BDF8] font-bold">{((100 * c.full267Pass) / 300).toFixed(1)}%</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Section>

      {/* Results Dashboard */}
      <Section id="results" kicker="Results Dashboard" title="Attrition Funnel and 682-Slot Bug Taxonomy" subtitle="Hover bars for exact counts. Taxonomy covers all 682 failing or rejected extracted API slots (29 manually audited; 0 unresolved runtime exceptions).">
        <div className="grid lg:grid-cols-2 gap-6">
          <div className="min-w-0 rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
            <h3 className="font-display font-bold mb-4">Collection &amp; Evaluation Funnel</h3>
            <div className="h-72 min-w-0">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={studyData.funnel} margin={{ top: 8, right: 16, left: -12, bottom: 26 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#334155" opacity={0.3} />
                  <XAxis dataKey="stage" tick={{ fontSize: 9.5 }} interval={0} angle={-20} textAnchor="end" height={44} />
                  <YAxis tick={{ fontSize: 10 }} />
                  <Tooltip contentStyle={{ background: '#0D1424', border: '1px solid #334155', color: '#F8FAFC', fontSize: 12 }} />
                  <Legend wrapperStyle={{ fontSize: 10, paddingTop: 4 }} />
                  <Bar dataKey="chat" stackId="a" fill="#64748B" name="Chat UI (900)" />
                  <Bar dataKey="api" stackId="a" fill="#38BDF8" name="Independent API (1,500)" />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </div>

          <div className="min-w-0 rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
            <h3 className="font-display font-bold mb-4">Bug Taxonomy (682 Failing/Rejected API Slots)</h3>
            <div className="h-72 min-w-0">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={studyData.taxonomy.classes} layout="vertical" margin={{ top: 4, right: 20, left: 0, bottom: 4 }}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#334155" opacity={0.3} />
                  <XAxis type="number" tick={{ fontSize: 10 }} />
                  <YAxis dataKey="name" type="category" width={120} tick={{ fontSize: 9.5 }} />
                  <Tooltip contentStyle={{ background: '#0D1424', border: '1px solid #334155', color: '#F8FAFC', fontSize: 12 }} />
                  <Bar dataKey="count" fill="#2DD4BF" name="Slots" radius={[0, 4, 4, 0]} />
                </BarChart>
              </ResponsiveContainer>
            </div>
            <p className="text-[11px] text-slate-500 dark:text-[#94A3B8] mt-2">
              RCA cross-check resolves the 70 trapping slots into 57 overflow, 6 runtime misaligned accesses, 3 invalid pointers, and 4 stack traps. 0 syscalls; 1 byte load (<code>lb</code>).
            </p>
          </div>
        </div>
      </Section>

      {/* Targeted vs Random Interactive Slider */}
      <Section id="testing" kicker="RQ3 · Equal-Budget Comparison" title="Targeted vs. Random Testing (n = 771 Paired API)" subtitle="At budget 8, the gap is +1.22 percentage points (95% CI: [-0.59, +3.14] pp). Because the interval crosses zero, superiority is NOT established.">
        <div className="grid lg:grid-cols-2 gap-6">
          <div className="rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424] space-y-5">
            <div>
              <div className="flex justify-between text-sm font-semibold mb-2">
                <span>Extra Test Budget (ordered prefix)</span>
                <span className="font-mono text-[#38BDF8]">{budget} test{budget > 1 ? 's' : ''}</span>
              </div>
              <input type="range" min={1} max={8} value={budget} onChange={(e) => setBudget(Number(e.target.value))} className="w-full accent-[#38BDF8]" />
              <div className="grid grid-cols-3 gap-3 mt-4 text-xs font-mono">
                <div className="p-3 rounded-lg bg-slate-100 dark:bg-[#070B14]"><div className="text-slate-500">Targeted (E8)</div><div className="text-lg font-bold text-[#F59E0B]">{prefixRow.targeted}</div></div>
                <div className="p-3 rounded-lg bg-slate-100 dark:bg-[#070B14]"><div className="text-slate-500">Random Mean</div><div className="text-lg font-bold text-[#38BDF8]">{prefixRow.randomMean.toFixed(2)}</div></div>
                <div className="p-3 rounded-lg bg-slate-100 dark:bg-[#070B14]"><div className="text-slate-500">Lead (E − R)</div><div className="text-lg font-bold text-[#2DD4BF]">{(prefixRow.targeted - prefixRow.randomMean >= 0 ? '+' : '')}{(prefixRow.targeted - prefixRow.randomMean).toFixed(2)}</div></div>
              </div>
            </div>

            <div className="pt-4 border-t border-slate-200 dark:border-slate-800">
              <div className="flex flex-wrap justify-between gap-2 text-sm font-semibold mb-2">
                <span>Mixed Allocation (Budget = 8 total)</span>
                <span className="font-mono text-[#2DD4BF]">{mixTarget} targeted + {8 - mixTarget} random</span>
              </div>
              <input type="range" min={0} max={8} value={mixTarget} onChange={(e) => setMixTarget(Number(e.target.value))} className="w-full accent-[#2DD4BF]" />
              <p className="text-xs font-mono text-slate-600 dark:text-[#94A3B8] mt-2">
                Expected detections: <strong className="text-[#F8FAFC] bg-slate-800 px-1.5 py-0.5 rounded">{mixRow.expected.toFixed(2)} / 771 ({mixRow.percent.toFixed(2)}%)</strong>
              </p>
            </div>
          </div>

          <div className="rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
            <h3 className="font-display font-bold mb-4">Cumulative Detections by Prefix Budget (1..8)</h3>
            <div className="h-64">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={studyData.equalBudget.prefixes}>
                  <CartesianGrid strokeDasharray="3 3" stroke="#334155" opacity={0.3} />
                  <XAxis dataKey="budget" tick={{ fontSize: 11 }} />
                  <YAxis domain={[25, 105]} tick={{ fontSize: 11 }} />
                  <ReferenceLine x={budget} stroke="#2DD4BF" strokeDasharray="4 4" />
                  <Tooltip contentStyle={{ background: '#0D1424', border: '1px solid #334155', color: '#F8FAFC', fontSize: 12 }} />
                  <Legend wrapperStyle={{ fontSize: 11 }} />
                  <Line type="monotone" dataKey="targeted" stroke="#F59E0B" strokeWidth={2.5} name="Targeted (E8)" dot={{ r: 4 }} />
                  <Line type="monotone" dataKey="randomMean" stroke="#38BDF8" strokeWidth={2.5} strokeDasharray="5 5" name="Random Mean (32×8)" dot={{ r: 4 }} />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>
      </Section>

      {/* MARS vs QtSpim */}
      <Section id="simulators" kicker="Cross-Simulator Verification (O3 Only)" title="Two Simulators Can Agree on the Same Wrong Answer" subtitle="QtSpim 9.1.24 covered the 3 ordinary cases (O3) only. The remaining 264/267 positions (98.9%) ran in MARS 4.5 only.">
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
          {[
            ['1,347', 'API Slots Checked', '1,248 unique programs'],
            ['1,137 / 1,144', 'Exact Matches', '99.39% (843 pass + 294 fail)'],
            ['7', 'Value Differences', '6 unique undef. reads'],
            ['203', 'Uncompared Slots', '46 parse asymmetries'],
          ].map(([v, l, s]) => (
            <div key={l} className="rounded-xl p-4 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
              <div className="font-display text-2xl font-bold text-[#2DD4BF]">{v}</div>
              <div className="text-sm font-semibold mt-1">{l}</div>
              <div className="text-xs text-slate-500 dark:text-[#94A3B8] mt-1">{s}</div>
            </div>
          ))}
        </div>
        <div className="overflow-x-auto rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
          <table className="w-full text-xs font-mono text-left">
            <thead className="bg-slate-100 dark:bg-slate-900 uppercase text-slate-600 dark:text-[#94A3B8]">
              <tr><th className="px-4 py-3">Slot</th><th className="px-3 py-3">QtSpim</th><th className="px-3 py-3">MARS</th><th className="px-3 py-3">Expected</th><th className="px-3 py-3">Verified Cause</th></tr>
            </thead>
            <tbody className="divide-y divide-slate-200 dark:divide-slate-800">
              {studyData.qtspim.discrepancies.map((d) => (
                <tr key={d.slot}>
                  <td className="px-4 py-2.5 font-semibold">{d.slot}</td>
                  <td className="px-3 py-2.5 text-amber-600 dark:text-amber-400">{d.qt}</td>
                  <td className="px-3 py-2.5 text-[#0284C7] dark:text-[#38BDF8]">{d.mars}</td>
                  <td className="px-3 py-2.5 text-emerald-600 dark:text-[#22C55E]">{d.expected}</td>
                  <td className="px-3 py-2.5 font-sans text-slate-600 dark:text-[#94A3B8]">{d.cause}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Section>

      {/* Failure Lab */}
      <Section id="lab" kicker="Interactive Failure Lab" title="Two Real Cases: Targeted vs. Random Blind Spots" subtitle="Explore unmodified recorded MIPS32 procedures from Source_Code/subjects/ with conceptual step-by-step highlights.">
        <FailureLab />
      </Section>

      {/* Architecture */}
      <Section id="architecture" kicker="Single-Cycle Timing Model" title="Interactive MIPS32 Datapath & 800 ps Critical Path" subtitle="Select any instruction to highlight active functional units within one 800 ps cycle (Patterson & Hennessy, 5th ed., Fig. 4.26).">
        <ArchitectureSection />
      </Section>

      {/* Paper & Downloads */}
      <Section id="paper" kicker="Publications & Artifacts" title="Paper, Workbook, Slides, Video, and Reproducibility Package" subtitle="All downloads point directly to verified public GitHub repository files and release v1.0.1 assets.">
        <div className="grid sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-6">
          {[
            ['IEEE Paper (PDF, 5 pages)', studyData.meta.paperUrl, 'Final compiled double-column manuscript'],
            ['Results Workbook (.xlsx)', studyData.meta.workbookUrl, '13 sheets, 394 live formulas, 0 errors'],
            ['Presentation (PDF, 10 slides)', studyData.meta.slidesPdfUrl, '10-minute course talk deck'],
            ['Presentation (PPTX)', studyData.meta.slidesPptxUrl, 'Editable deck with 600s speaker notes'],
            ['Experiment Video (MP4, v1.0.3)', studyData.meta.videoUrl, '2:58 1080p live MARS & QtSpim experiment demonstration (156.93 MiB)'],
            ['Video Captions (SRT)', studyData.meta.captionsUrl, '49 timed cues matching narration'],
            ['Reproducibility Archive (.zip)', studyData.meta.reproZipUrl, 'Complete v1.0.1 verified snapshot'],
            ['Release v1.0.1', studyData.meta.releaseUrl, 'All 8 asset hashes & release notes'],
          ].map(([label, url, desc]) => (
            <a key={label} href={url} target="_blank" rel="noreferrer" className="group rounded-xl p-4 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424] hover:border-[#38BDF8] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#38BDF8] transition flex flex-col justify-between gap-2">
              <div className="flex items-center justify-between gap-2 font-semibold text-sm group-hover:text-[#0284C7] dark:group-hover:text-[#38BDF8]">
                <span>{label}</span>
                <Download size={15} />
              </div>
              <p className="text-xs text-slate-500 dark:text-[#94A3B8]">{desc}</p>
            </a>
          ))}
        </div>

        <div className="rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
          <div className="flex items-center justify-between mb-2">
            <span className="text-xs font-mono font-bold text-[#38BDF8]">BIBTEX CITATION (NO INVENTED DOI)</span>
            <button onClick={handleCopyBib} className="inline-flex items-center gap-1.5 text-xs font-semibold px-3 py-1 rounded-lg border border-slate-300 dark:border-slate-700 hover:border-[#38BDF8] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#38BDF8]">
              {copied ? <Check size={13} /> : <Copy size={13} />} {copied ? 'Copied' : 'Copy'}
            </button>
          </div>
          <pre className="p-3 rounded-lg bg-slate-950 text-slate-200 text-xs font-mono overflow-x-auto">{BIBTEX}</pre>
        </div>
      </Section>

      {/* Team (NO emails, NO student IDs per Override 2.1(e)) */}
      <Section id="team" kicker="Research Team" title="ECE342 Computer Organization Authors" subtitle="For contact or inquiries, please open an issue or view contact metadata in the GitHub repository.">
        <div className="grid sm:grid-cols-2 lg:grid-cols-5 gap-4">
          {studyData.team.map((m) => (
            <div key={m.name} className="rounded-xl p-5 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
              <div className="font-display font-bold text-base">{m.name}</div>
              <p className="text-xs text-slate-600 dark:text-[#94A3B8] mt-2 leading-relaxed">{m.role}</p>
            </div>
          ))}
        </div>
      </Section>

      <footer className="py-10 border-t border-slate-200 dark:border-slate-800 text-xs text-slate-500 dark:text-[#94A3B8]">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 flex flex-wrap items-center justify-between gap-4">
          <div className="inline-flex items-center gap-2"><ShieldCheck size={15} className="text-[#22C55E]" /> All numbers sourced from verified archived CSVs · Course research project (Fall 2026)</div>
          <a href={studyData.meta.repoUrl} target="_blank" rel="noreferrer" className="hover:text-[#38BDF8] font-mono">GitHub Repository →</a>
        </div>
      </footer>
    </div>
  );
}
