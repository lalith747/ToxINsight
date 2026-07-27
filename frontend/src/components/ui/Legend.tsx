import { useState } from 'react';
import { HelpCircle, ChevronDown, ChevronUp } from 'lucide-react';

// ── Types ─────────────────────────────────────────────────────────────────────
export interface LegendItem {
  label: string;
  description: string;
  type: 'symbol' | 'term';
  badge?: React.ReactNode; // optional visual swatch/badge next to the label
}

interface LegendProps {
  items: LegendItem[];
  /** Optional title override. Defaults to "Legend" */
  title?: string;
}

// ── Helper: group items by type ───────────────────────────────────────────────
function groupItems(items: LegendItem[]) {
  const symbols = items.filter(i => i.type === 'symbol');
  const terms = items.filter(i => i.type === 'term');
  return { symbols, terms };
}

// ── Row renderer ─────────────────────────────────────────────────────────────
function LegendRow({ item }: { item: LegendItem }) {
  return (
    <div className="flex items-start gap-3 py-2 border-b border-gray-100 last:border-0">
      <div className="min-w-[130px] flex items-center gap-1.5 shrink-0">
        {item.badge && <span className="shrink-0">{item.badge}</span>}
        <span className="text-xs font-bold text-gray-800 font-mono">{item.label}</span>
      </div>
      <span className="text-xs text-gray-600 leading-relaxed">{item.description}</span>
    </div>
  );
}

// ── Section heading ───────────────────────────────────────────────────────────
function SectionHeading({ label }: { label: string }) {
  return (
    <div className="text-[10px] font-extrabold uppercase tracking-widest text-gray-400 pt-3 pb-1 first:pt-0">
      {label}
    </div>
  );
}

// ── Main component ────────────────────────────────────────────────────────────
export default function Legend({ items, title = 'Legend' }: LegendProps) {
  const [open, setOpen] = useState(false);
  const { symbols, terms } = groupItems(items);

  return (
    <div className="mt-4">
      {/* Toggle button */}
      <button
        onClick={() => setOpen(o => !o)}
        className="flex items-center gap-2 text-xs font-bold text-gray-500 border border-gray-300 bg-white px-3 py-1.5 hover:border-[var(--color-primary)] hover:text-[var(--color-primary)] transition-colors"
      >
        <HelpCircle className="w-3.5 h-3.5 shrink-0" />
        {title}
        {open
          ? <ChevronUp className="w-3 h-3 shrink-0" />
          : <ChevronDown className="w-3 h-3 shrink-0" />
        }
      </button>

      {/* Expandable panel */}
      {open && (
        <div className="mt-1 border border-gray-200 bg-white px-4 py-2 max-w-2xl">
          {symbols.length > 0 && (
            <>
              <SectionHeading label="Symbols & Badges" />
              {symbols.map((item, i) => <LegendRow key={i} item={item} />)}
            </>
          )}
          {terms.length > 0 && (
            <>
              <SectionHeading label="Terms" />
              {terms.map((item, i) => <LegendRow key={i} item={item} />)}
            </>
          )}
        </div>
      )}
    </div>
  );
}
