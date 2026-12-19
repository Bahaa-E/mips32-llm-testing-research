import React, { useState } from 'react';
import studyData from '../data/studyData.json';
import { HeroDatapath } from './HeroDatapath';

const INSTRS = ['ADD', 'SUB', 'LW', 'SW', 'BEQ', 'SLL', 'SRA', 'JR'];

export const ArchitectureSection: React.FC = () => {
  const [instr, setInstr] = useState('LW');

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap gap-2">
        {INSTRS.map((k) => (
          <button
            key={k}
            onClick={() => setInstr(k)}
            className={`px-3.5 py-1.5 rounded-lg text-xs font-mono font-bold border transition ${
              instr === k
                ? 'bg-[#2DD4BF] text-[#070B14] border-[#2DD4BF]'
                : 'bg-white dark:bg-[#0D1424] border-slate-300 dark:border-slate-700 hover:border-[#2DD4BF]'
            }`}
          >
            {k}
          </button>
        ))}
      </div>

      <HeroDatapath activeInstr={instr} />

      <div className="grid md:grid-cols-5 gap-3">
        {studyData.delay.stages.map((st) => (
          <div key={st.name} className="rounded-xl p-4 border border-slate-200 dark:border-slate-800 bg-white dark:bg-[#0D1424]">
            <div className="text-xs font-mono text-[#38BDF8] font-bold">{st.name}</div>
            <div className="text-2xl font-display font-bold mt-1">{st.ps} ps</div>
            <div className="text-xs text-slate-500 dark:text-[#94A3B8] mt-1">{st.label}</div>
          </div>
        ))}
      </div>

      <div className="rounded-xl p-4 border border-sky-500/30 bg-sky-500/10 text-sm">
        <strong>A6 Sign-Extension Example (theoretical single-cycle estimate):</strong>{' '}
        <code className="font-mono">3 instructions × 800 ps = 2,400 ps (2.4 ns)</code> for GPT-6.3 Light&apos;s shortest solution (reference <code>A6.s</code> uses 4 effective instructions = 3.2 ns). Assumes Patterson &amp; Hennessy Fig. 4.26 delays; theoretical clock latency is distinct from MARS/QtSpim wall-clock time.
      </div>
    </div>
  );
};
