import React, { useState, useEffect } from 'react';
import { Play, Pause, SkipForward, SkipBack, RotateCcw } from 'lucide-react';
import studyData from '../data/studyData.json';

interface TraceStep {
  line: number;
  label: string;
  note: string;
  status: 'info' | 'pass' | 'fail';
}

const SCENARIOS: Record<string, { title: string; subtitle: string; input: string; expected: string; observed: string; badge: string; steps: TraceStep[] }> = {
  Q8192_L3_R01: {
    title: 'Q8192_L3_R01 — Digit Count of |x|',
    subtitle: 'Passed all 3 ordinary inputs and all 32 random groups; caught ONLY by targeted E8 (x = 0).',
    input: 'x = 0  (targeted test E1)',
    expected: '1',
    observed: '0',
    badge: 'E8 Caught · R256 Missed (0/32)',
    steps: [
      { line: 10, label: 'bltz $a0, p_negate', note: 'x = 0 is not negative, so branch is not taken.', status: 'info' },
      { line: 12, label: 'move $t0, $a0', note: '$t0 holds 0.', status: 'info' },
      { line: 20, label: 'li $t1, 0', note: 'Initializes digit counter $t1 to 0.', status: 'info' },
      { line: 22, label: 'beq $t0, $zero, p_done', note: 'BUG: comment states "exactly one digit", yet $t1 is still 0 before jumping to p_done!', status: 'fail' },
      { line: 33, label: 'move $v0, $t1', note: 'Returns 0 instead of expected 1.', status: 'fail' },
    ],
  },
  Q8192_R3_R08: {
    title: 'Q8192_R3_R08 — Longest Strictly Increasing Run',
    subtitle: 'Passed ALL 3 ordinary inputs AND ALL 8 targeted tests; failed ALL 32 random groups!',
    input: 'Random array with non-increasing element pair',
    expected: '2  (best run length)',
    observed: '7  (counter never reset!)',
    badge: 'E8 Missed (8/8 P) · R256 Caught (32/32)',
    steps: [
      { line: 25, label: 'li $s2, 1 / li $s3, 1', note: 'Initializes current run ($s2=1) and best run ($s3=1).', status: 'info' },
      { line: 37, label: 'slt $t5, $t4, $t3', note: 'Checks whether a[i-1] < a[i]. When false, jumps to p_reset.', status: 'info' },
      { line: 45, label: 'p_reset: slt $t5, $s3, $s2', note: 'Updates best run $s3 if current run $s2 is larger.', status: 'info' },
      { line: 49, label: 'move $s3, $s2  (missing li $s2, 1!)', note: 'BUG: p_reset never resets $s2 = 1! Subsequent increasing pairs keep accumulating onto the old run.', status: 'fail' },
      { line: 65, label: 'move $v0, $s3', note: 'Returns inflated cumulative count across disconnected runs.', status: 'fail' },
    ],
  },
};

export const FailureLab: React.FC = () => {
  const [selected, setSelected] = useState<'Q8192_L3_R01' | 'Q8192_R3_R08'>('Q8192_L3_R01');
  const [stepIdx, setStepIdx] = useState(0);
  const [playing, setPlaying] = useState(false);

  const example = studyData.failureLab.find((e) => e.slot === selected)!;
  const scen = SCENARIOS[selected];
  const curStep = scen.steps[stepIdx];
  const codeLines = example.code.split('\n');

  useEffect(() => {
    setStepIdx(0);
    setPlaying(false);
  }, [selected]);

  useEffect(() => {
    if (!playing) return;
    const t = setInterval(() => {
      setStepIdx((prev) => {
        if (prev >= scen.steps.length - 1) {
          setPlaying(false);
          return prev;
        }
        return prev + 1;
      });
    }, 1500);
    return () => clearInterval(t);
  }, [playing, scen.steps.length]);

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap gap-3">
        {(['Q8192_L3_R01', 'Q8192_R3_R08'] as const).map((id) => (
          <button
            key={id}
            onClick={() => setSelected(id)}
            className={`px-4 py-2 rounded-lg text-sm font-mono font-semibold border transition ${
              selected === id
                ? 'bg-[#38BDF8] text-[#070B14] border-[#38BDF8]'
                : 'bg-white dark:bg-[#0D1424] border-slate-300 dark:border-slate-700 hover:border-[#38BDF8]'
            }`}
          >
            {id}
          </button>
        ))}
      </div>

      <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424] overflow-hidden">
        <div className="px-5 py-4 border-b border-slate-200 dark:border-slate-800 flex flex-wrap items-center justify-between gap-3">
          <div>
            <h3 className="font-display text-lg font-bold">{scen.title}</h3>
            <p className="text-sm text-slate-600 dark:text-[#94A3B8]">{scen.subtitle}</p>
          </div>
          <span className="px-3 py-1 rounded-full text-xs font-mono font-semibold bg-rose-500/15 text-rose-600 dark:text-[#F87171] border border-rose-500/30">
            {scen.badge}
          </span>
        </div>

        <div className="grid lg:grid-cols-2 divide-y lg:divide-y-0 lg:divide-x divide-slate-200 dark:divide-slate-800">
          <div className="p-4 max-h-[420px] overflow-auto bg-slate-950 text-slate-200 font-mono text-xs leading-relaxed">
            {codeLines.map((ln, idx) => {
              const lineNo = idx + 1;
              const isActive = lineNo === curStep.line;
              return (
                <div
                  key={idx}
                  className={`flex gap-3 px-2 py-0.5 rounded ${
                    isActive
                      ? curStep.status === 'fail'
                        ? 'bg-rose-500/25 border-l-2 border-[#F87171]'
                        : 'bg-sky-500/20 border-l-2 border-[#38BDF8]'
                      : ''
                  }`}
                >
                  <span className="w-6 text-right text-slate-600 select-none">{lineNo}</span>
                  <span className="whitespace-pre">{ln || ' '}</span>
                </div>
              );
            })}
          </div>

          <div className="p-5 flex flex-col justify-between gap-4">
            <div className="space-y-4">
              <div className="grid grid-cols-3 gap-2 text-xs font-mono">
                <div className="p-3 rounded-lg bg-slate-100 dark:bg-[#070B14] border border-slate-200 dark:border-slate-800">
                  <div className="text-slate-500">Input</div>
                  <div className="font-semibold mt-1">{scen.input}</div>
                </div>
                <div className="p-3 rounded-lg bg-emerald-500/10 border border-emerald-500/30">
                  <div className="text-emerald-700 dark:text-[#22C55E]">Expected</div>
                  <div className="font-bold text-base mt-1 text-emerald-700 dark:text-[#22C55E]">{scen.expected}</div>
                </div>
                <div className="p-3 rounded-lg bg-rose-500/10 border border-rose-500/30">
                  <div className="text-rose-700 dark:text-[#F87171]">Observed</div>
                  <div className="font-bold text-base mt-1 text-rose-700 dark:text-[#F87171]">{scen.observed}</div>
                </div>
              </div>

              <div className="p-4 rounded-xl bg-slate-100 dark:bg-[#070B14] border border-slate-200 dark:border-slate-800">
                <div className="text-xs font-mono text-[#38BDF8] mb-1">
                  Conceptual Trace Step {stepIdx + 1} / {scen.steps.length} · Line {curStep.line}
                </div>
                <div className="font-mono text-sm font-semibold mb-1">{curStep.label}</div>
                <p className="text-sm text-slate-600 dark:text-[#94A3B8]">{curStep.note}</p>
              </div>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                Source SHA-256: <code className="font-mono">{example.hash.slice(0, 16)}…</code> · O3: <code>{example.ordinary}</code> · E8: <code>{example.targeted}</code> · R256 groups wrong: <code>{example.randomGroupsWrong}/32</code>.
              </p>
            </div>

            <div className="flex flex-wrap items-center gap-2 pt-2 border-t border-slate-200 dark:border-slate-800">
              <button onClick={() => setPlaying((p) => !p)} className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-[#38BDF8] text-[#070B14]">
                {playing ? <Pause size={14} /> : <Play size={14} />} {playing ? 'Pause' : 'Play'}
              </button>
              <button onClick={() => setStepIdx((i) => Math.max(0, i - 1))} disabled={stepIdx === 0} className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs border border-slate-300 dark:border-slate-700 disabled:opacity-40">
                <SkipBack size={14} /> Prev
              </button>
              <button onClick={() => setStepIdx((i) => Math.min(scen.steps.length - 1, i + 1))} disabled={stepIdx >= scen.steps.length - 1} className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs border border-slate-300 dark:border-slate-700 disabled:opacity-40">
                Next <SkipForward size={14} />
              </button>
              <button onClick={() => { setPlaying(false); setStepIdx(0); }} className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg text-xs border border-slate-300 dark:border-slate-700">
                <RotateCcw size={14} /> Reset
              </button>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
