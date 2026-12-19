import React from 'react';

interface Props {
  activeInstr?: string;
}

const INSTR_PATHS: Record<string, { nodes: string[]; wires: string[]; desc: string }> = {
  ALL: {
    nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'DMEM', 'MUX'],
    wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'alu-dmem', 'dmem-wb', 'wb-reg'],
    desc: 'Illustrative single-cycle flow (800 ps critical path, NOT pipelined).',
  },
  ADD: { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'MUX'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'wb-reg'], desc: 'R-type ALU add: reads rs/rt, writes rd (IF+ID+EX+WB = 600 ps used of 800 ps).' },
  SUB: { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'MUX'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'wb-reg'], desc: 'R-type ALU sub: trapping signed subtract (overflow traps on INT_MIN).' },
  LW:  { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'DMEM', 'MUX'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'alu-dmem', 'dmem-wb', 'wb-reg'], desc: 'Load word: critical path instruction (IF 200 + ID 100 + EX 200 + MEM 200 + WB 100 = 800 ps).' },
  SW:  { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'DMEM'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'alu-dmem'], desc: 'Store word: writes rt to memory at rs + imm (700 ps used; no WB).' },
  BEQ: { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu'], desc: 'Branch equal: compares rs and rt in ALU to select next PC (500 ps used).' },
  SLL: { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'MUX'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'wb-reg'], desc: 'Logical shift left by shamt; writes rd (600 ps used).' },
  SRA: { nodes: ['PC', 'IMEM', 'CTRL', 'REG', 'ALU', 'MUX'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl', 'reg-alu', 'wb-reg'], desc: 'Arithmetic shift right preserving sign bit (used in A2 floor average).' },
  JR:  { nodes: ['PC', 'IMEM', 'CTRL', 'REG'], wires: ['pc-imem', 'imem-reg', 'imem-ctrl'], desc: 'Jump register: loads PC directly from $ra (300 ps used).' },
};

export const HeroDatapath: React.FC<Props> = ({ activeInstr = 'ALL' }) => {
  const info = INSTR_PATHS[activeInstr] || INSTR_PATHS.ALL;
  const on = (id: string) => info.nodes.includes(id);
  const wOn = (id: string) => info.wires.includes(id);

  const boxClass = (id: string) =>
    on(id)
      ? 'fill-sky-950/70 dark:fill-[#0D1424] stroke-[#38BDF8] transition-all duration-300'
      : 'fill-slate-100 dark:fill-[#0B1220] stroke-slate-300 dark:stroke-slate-700 opacity-50 transition-all duration-300';

  const wireBase = 'fill-none stroke-slate-300 dark:stroke-slate-700/80 stroke-[2]';
  const wirePulse = (id: string) =>
    wOn(id)
      ? 'fill-none stroke-[#2DD4BF] stroke-[2.4] signal-pulse'
      : 'hidden';

  return (
    <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white/80 dark:bg-[#0D1424]/90 p-4 shadow-lg">
      <div className="mb-2 flex items-center justify-between text-xs font-mono text-slate-500 dark:text-[#94A3B8]">
        <span>SINGLE-CYCLE MIPS32 DATAPATH</span>
        <span className="text-[#2DD4BF]">800 ps · 1.25 GHz</span>
      </div>
      <svg viewBox="0 0 640 270" className="w-full h-auto" role="img" aria-label={`Single-cycle MIPS32 datapath diagram highlighting ${activeInstr}`}>
        {/* Base wires */}
        <path d="M 68 124 L 104 124" className={wireBase} />
        <path d="M 184 114 L 228 114" className={wireBase} />
        <path d="M 184 138 L 228 138" className={wireBase} />
        <path d="M 144 82 L 144 46 L 268 46" className={wireBase} />
        <path d="M 318 114 L 368 114" className={wireBase} />
        <path d="M 318 140 L 368 140" className={wireBase} />
        <path d="M 442 124 L 484 124" className={wireBase} />
        <path d="M 564 124 L 598 124 L 598 220 L 273 220 L 273 170" className={wireBase} />

        {/* Active animated pulses */}
        <path d="M 68 124 L 104 124" className={wirePulse('pc-imem')} />
        <path d="M 184 114 L 228 114" className={wirePulse('imem-reg')} />
        <path d="M 184 138 L 228 138" className={wirePulse('imem-reg')} />
        <path d="M 144 82 L 144 46 L 268 46" className={wirePulse('imem-ctrl')} />
        <path d="M 318 114 L 368 114" className={wirePulse('reg-alu')} />
        <path d="M 318 140 L 368 140" className={wirePulse('reg-alu')} />
        <path d="M 442 124 L 484 124" className={wirePulse('alu-dmem')} />
        <path d="M 564 124 L 598 124 L 598 220 L 273 220 L 273 170" className={wirePulse('wb-reg')} />

        {/* Blocks */}
        <rect x="20" y="92" width="48" height="64" rx="6" strokeWidth="1.8" className={boxClass('PC')} />
        <text x="44" y="122" textAnchor="middle" className="fill-slate-900 dark:fill-[#F8FAFC] text-[12px] font-mono font-bold">PC</text>
        <text x="44" y="138" textAnchor="middle" className="fill-slate-500 dark:fill-[#94A3B8] text-[9px] font-mono">32b</text>

        <rect x="104" y="82" width="80" height="86" rx="6" strokeWidth="1.8" className={boxClass('IMEM')} />
        <text x="144" y="120" textAnchor="middle" className="fill-slate-900 dark:fill-[#F8FAFC] text-[12px] font-mono font-bold">IMEM</text>
        <text x="144" y="138" textAnchor="middle" className="fill-[#38BDF8] text-[9px] font-mono">IF 200ps</text>

        <rect x="268" y="24" width="102" height="44" rx="6" strokeWidth="1.6" className={boxClass('CTRL')} />
        <text x="319" y="45" textAnchor="middle" className="fill-slate-900 dark:fill-[#F8FAFC] text-[11px] font-mono font-bold">Control Unit</text>
        <text x="319" y="59" textAnchor="middle" className="fill-slate-500 dark:fill-[#94A3B8] text-[8.5px] font-mono">RegDst · ALUOp</text>

        <rect x="228" y="82" width="90" height="86" rx="6" strokeWidth="1.8" className={boxClass('REG')} />
        <text x="273" y="120" textAnchor="middle" className="fill-slate-900 dark:fill-[#F8FAFC] text-[12px] font-mono font-bold">RegFile</text>
        <text x="273" y="138" textAnchor="middle" className="fill-[#38BDF8] text-[9px] font-mono">ID 100ps</text>

        <rect x="368" y="84" width="74" height="82" rx="6" strokeWidth="1.8" className={boxClass('ALU')} />
        <text x="405" y="120" textAnchor="middle" className="fill-slate-900 dark:fill-[#F8FAFC] text-[12px] font-mono font-bold">ALU</text>
        <text x="405" y="138" textAnchor="middle" className="fill-[#2DD4BF] text-[9px] font-mono">EX 200ps</text>

        <rect x="484" y="82" width="80" height="86" rx="6" strokeWidth="1.8" className={boxClass('DMEM')} />
        <text x="524" y="120" textAnchor="middle" className="fill-slate-900 dark:fill-[#F8FAFC] text-[12px] font-mono font-bold">DMEM</text>
        <text x="524" y="138" textAnchor="middle" className="fill-[#38BDF8] text-[9px] font-mono">MEM 200ps</text>

        <rect x="408" y="203" width="90" height="34" rx="5" strokeWidth="1.6" className={boxClass('MUX')} />
        <text x="453" y="224" textAnchor="middle" className="fill-[#22C55E] text-[9.5px] font-mono font-bold">WB MUX 100ps</text>

        <text x="320" y="258" textAnchor="middle" className="fill-slate-500 dark:fill-[#94A3B8] text-[10px] font-sans">
          {info.desc}
        </text>
      </svg>
    </div>
  );
};
