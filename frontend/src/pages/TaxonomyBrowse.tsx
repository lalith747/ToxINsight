import { useState, useMemo, useCallback } from 'react';
import { Link } from 'react-router-dom';
import { ChevronRight, ChevronDown, Search, X, ExternalLink } from 'lucide-react';
import { useTaxonomyTree, type FamilyNode, type GenusNode, type SpeciesNode } from '../api/queries/useTaxonomy';
import Legend, { type LegendItem } from '../components/ui/Legend';

// ─── Family colour palette (deterministic by index) ──────────────────────────
const FAMILY_COLORS = [
  { bg: '#1a274400', accent: '#1e40af', bar: '#3b82f6' },  // blue
  { bg: '#00000000', accent: '#b45309', bar: '#f59e0b' },  // amber
  { bg: '#00000000', accent: '#065f46', bar: '#10b981' },  // emerald
  { bg: '#00000000', accent: '#6d28d9', bar: '#8b5cf6' },  // violet
  { bg: '#00000000', accent: '#9f1239', bar: '#f43f5e' },  // rose
  { bg: '#00000000', accent: '#075985', bar: '#0ea5e9' },  // sky
  { bg: '#00000000', accent: '#3f6212', bar: '#84cc16' },  // lime
  { bg: '#00000000', accent: '#7c2d12', bar: '#f97316' },  // orange
];

// ─── Badge: protein count pill ───────────────────────────────────────────────
function CountBadge({ count, color }: { count: number; color: string }) {
  return (
    <span
      className="text-[10px] font-bold px-1.5 py-0.5 rounded-full min-w-[22px] text-center leading-none text-white"
      style={{ background: color }}
    >
      {count > 9999 ? '9999+' : count}
    </span>
  );
}

// ─── Species row ─────────────────────────────────────────────────────────────
function SpeciesRow({ sp, accent, highlight }: { sp: SpeciesNode; accent: string; highlight: string }) {
  const name = sp.scientific_name;
  const lo = highlight.toLowerCase();
  const idx = lo ? name.toLowerCase().indexOf(lo) : -1;

  return (
    <div className="flex items-center gap-2 py-1.5 px-3 rounded hover:bg-gray-50 transition-colors group">
      <div className="w-1.5 h-1.5 rounded-full shrink-0" style={{ background: accent }} />
      <div className="flex-1 min-w-0">
        <Link
          to={`/search?species_id=${sp.id}`}
          className="text-xs italic font-medium text-gray-700 hover:underline group-hover:text-blue-700 transition-colors truncate block"
        >
          {idx >= 0 ? (
            <>
              {name.slice(0, idx)}
              <mark className="bg-yellow-200 text-gray-900 not-italic">{name.slice(idx, idx + lo.length)}</mark>
              {name.slice(idx + lo.length)}
            </>
          ) : name}
        </Link>
        {sp.common_name && (
          <span className="text-[10px] text-gray-400 block">{sp.common_name}</span>
        )}
      </div>
      <div className="flex items-center gap-1.5 shrink-0">
        <span className="text-[10px] text-gray-400 font-mono">{sp.protein_count} protein{sp.protein_count !== 1 ? 's' : ''}</span>
        <Link
          to={`/search?species_id=${sp.id}`}
          className="opacity-0 group-hover:opacity-100 transition-opacity text-blue-500 hover:text-blue-700"
          title="Browse proteins"
        >
          <ExternalLink className="w-3 h-3" />
        </Link>
      </div>
    </div>
  );
}

// ─── Genus block ─────────────────────────────────────────────────────────────
function GenusBlock({
  genus, accent, barColor, highlight, forceOpen
}: {
  genus: GenusNode; accent: string; barColor: string; highlight: string; forceOpen: boolean;
}) {
  const [open, setOpen] = useState(false);
  const isOpen = forceOpen || open;

  const visibleSpecies = useMemo(() => {
    if (!highlight) return genus.species;
    return genus.species.filter(s =>
      s.scientific_name.toLowerCase().includes(highlight.toLowerCase()) ||
      (s.common_name?.toLowerCase().includes(highlight.toLowerCase()))
    );
  }, [genus.species, highlight]);

  if (highlight && visibleSpecies.length === 0) return null;

  return (
    <div className="border-l-2 ml-3 mt-1" style={{ borderColor: barColor + '60' }}>
      <button
        onClick={() => setOpen(v => !v)}
        className="w-full flex items-center gap-2 px-3 py-1.5 hover:bg-gray-50 transition-colors text-left"
      >
        {isOpen
          ? <ChevronDown className="w-3.5 h-3.5 text-gray-400 shrink-0" />
          : <ChevronRight className="w-3.5 h-3.5 text-gray-400 shrink-0" />}
        <span className="text-sm font-semibold italic text-gray-800 flex-1">{genus.name}</span>
        <span className="text-[10px] text-gray-400 font-medium mr-1">
          {genus.species.length} sp.
        </span>
        <CountBadge count={genus.protein_count} color={barColor} />
      </button>

      {isOpen && (
        <div className="pb-1">
          {visibleSpecies.map(sp => (
            <SpeciesRow key={sp.id} sp={sp} accent={accent} highlight={highlight} />
          ))}
        </div>
      )}
    </div>
  );
}

// ─── Family card ──────────────────────────────────────────────────────────────
function FamilyCard({
  family, colorIdx, highlight, globalOpen
}: {
  family: FamilyNode; colorIdx: number; highlight: string; globalOpen: boolean;
}) {
  const [open, setOpen] = useState(false);
  const isOpen = globalOpen || open;
  const palette = FAMILY_COLORS[colorIdx % FAMILY_COLORS.length];
  const maxProteins = Math.max(...family.genera.map(g => g.protein_count), 1);

  const visibleGenera = useMemo(() => {
    if (!highlight) return family.genera;
    return family.genera.filter(g =>
      g.name.toLowerCase().includes(highlight.toLowerCase()) ||
      g.species.some(s =>
        s.scientific_name.toLowerCase().includes(highlight.toLowerCase()) ||
        s.common_name?.toLowerCase().includes(highlight.toLowerCase())
      )
    );
  }, [family.genera, highlight]);

  if (highlight && visibleGenera.length === 0) return null;

  return (
    <div className="border border-gray-200 rounded-sm overflow-hidden bg-white shadow-sm">
      {/* Family header */}
      <button
        onClick={() => setOpen(v => !v)}
        className="w-full flex items-center gap-3 px-4 py-3 hover:bg-gray-50 transition-colors text-left border-b border-gray-100"
      >
        <div
          className="w-1 self-stretch rounded-full shrink-0"
          style={{ background: palette.bar }}
        />
        {isOpen
          ? <ChevronDown className="w-4 h-4 text-gray-400 shrink-0" />
          : <ChevronRight className="w-4 h-4 text-gray-400 shrink-0" />}
        <span className="text-sm font-bold tracking-wide text-gray-900 flex-1">{family.name}</span>
        <div className="flex items-center gap-3 text-xs text-gray-500">
          <span>{family.genera.length} genera</span>
          <span>{family.species_count} species</span>
          <CountBadge count={family.protein_count} color={palette.bar} />
        </div>
      </button>

      {isOpen && (
        <div className="p-2">
          {/* Genus protein-count bar chart */}
          <div className="px-3 pt-2 pb-1 mb-2 border-b border-gray-100">
            <div className="text-[10px] text-gray-400 uppercase tracking-wider font-bold mb-2">Proteins per genus</div>
            <div className="flex flex-col gap-1">
              {family.genera.slice(0, 12).map(g => (
                <div key={g.name} className="flex items-center gap-2">
                  <span className="text-[10px] italic text-gray-600 w-28 truncate shrink-0">{g.name}</span>
                  <div className="flex-1 h-2.5 bg-gray-100 rounded-full overflow-hidden">
                    <div
                      className="h-full rounded-full transition-all"
                      style={{
                        width: `${Math.max(3, (g.protein_count / maxProteins) * 100)}%`,
                        background: palette.bar,
                        opacity: 0.85
                      }}
                    />
                  </div>
                  <span className="text-[10px] font-mono text-gray-500 w-8 text-right shrink-0">{g.protein_count}</span>
                </div>
              ))}
              {family.genera.length > 12 && (
                <div className="text-[10px] text-gray-400 italic pl-30 mt-0.5">
                  +{family.genera.length - 12} more genera
                </div>
              )}
            </div>
          </div>

          {/* Genus tree */}
          {visibleGenera.map(genus => (
            <GenusBlock
              key={genus.name}
              genus={genus}
              accent={palette.accent}
              barColor={palette.bar}
              highlight={highlight}
              forceOpen={!!highlight}
            />
          ))}
        </div>
      )}
    </div>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────
const TAXONOMY_LEGEND_ITEMS: LegendItem[] = [
  { type: 'term', label: 'Taxonomic Family', description: 'Evolutionary lineage classification (e.g., Elapidae, Viperidae). Not to be confused with Protein Family.' },
  { type: 'term', label: 'Genus', description: 'A taxonomic rank above species and below family (e.g., Naja, Crotalus).' },
  { type: 'term', label: 'Species', description: 'The basic unit of biological classification.' },
];

export default function TaxonomyBrowse() {
  const { data: tree, isPending, isError, error } = useTaxonomyTree();
  const [query, setQuery] = useState('');
  const [expandAll, setExpandAll] = useState(false);
  const [sortBy, setSortBy] = useState<'name' | 'proteins' | 'species'>('proteins');

  const sortedFamilies = useMemo(() => {
    if (!tree) return [];
    const fams = [...tree.families];
    if (sortBy === 'proteins') return fams.sort((a, b) => b.protein_count - a.protein_count);
    if (sortBy === 'species') return fams.sort((a, b) => b.species_count - a.species_count);
    return fams.sort((a, b) => a.name.localeCompare(b.name));
  }, [tree, sortBy]);

  const totalProteins = 2078;
  const totalSpecies = 237;

  const unclassifiedSpecies = useMemo(() => {
    if (!tree) return 0;
    return totalSpecies - tree.families.reduce((s, f) => s + f.species_count, 0);
  }, [tree]);

  const unclassifiedProteins = useMemo(() => {
    if (!tree) return 0;
    return totalProteins - tree.families.reduce((s, f) => s + f.protein_count, 0);
  }, [tree]);

  const clearSearch = useCallback(() => setQuery(''), []);

  if (isPending) {
    return (
      <div className="flex flex-col gap-4">
        <div className="p-6 border border-gray-200 bg-white text-center">
          <div className="spinner mx-auto mb-3" style={{ width: 28, height: 28, borderWidth: 3 }} />
          <p className="text-sm text-gray-500 font-medium">Building taxonomy hierarchy...</p>
        </div>
      </div>
    );
  }

  if (isError) {
    return (
      <div className="p-4 border border-red-400 bg-red-50 text-red-700 font-bold text-sm">
        Error loading taxonomy: {error?.message}
      </div>
    );
  }

  const dq = query.toLowerCase();

  return (
    <div className="flex flex-col gap-4">

      {/* ── Summary stats bar ── */}
      <div className="grid grid-cols-3 divide-x divide-gray-200 border border-gray-200 bg-white">
        {[
          { label: 'Taxonomic Families', value: tree!.families.length },
          { label: 'Species', value: totalSpecies.toLocaleString() },
          { label: 'Toxin Proteins', value: totalProteins.toLocaleString() },
        ].map(({ label, value }) => (
          <div key={label} className="px-5 py-3 text-center">
            <div className="text-xl font-bold text-[var(--color-primary)]">{value}</div>
            <div className="text-xs text-gray-500 font-medium mt-0.5">{label}</div>
          </div>
        ))}
      </div>

      {/* ── Controls ── */}
      <div className="flex gap-2 items-center">
        <div className="relative flex-1">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-gray-400 pointer-events-none" />
          <input
            type="text"
            value={query}
            onChange={e => { setQuery(e.target.value); setExpandAll(!!e.target.value); }}
            placeholder="Filter by family, genus or species..."
            className="w-full pl-9 pr-8 py-2 border border-gray-300 text-sm font-medium focus:outline-none focus:border-[var(--color-primary)] bg-white"
          />
          {query && (
            <button onClick={clearSearch} className="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-700">
              <X className="w-4 h-4" />
            </button>
          )}
        </div>

        <div className="flex gap-0 border border-gray-300 overflow-hidden">
          {(['proteins', 'species', 'name'] as const).map(s => (
            <button
              key={s}
              onClick={() => setSortBy(s)}
              className={`px-3 py-2 text-xs font-bold transition-colors capitalize ${
                sortBy === s ? 'bg-[var(--color-primary)] text-white' : 'bg-white text-gray-600 hover:bg-gray-50'
              }`}
            >
              {s === 'proteins' ? 'By Proteins' : s === 'species' ? 'By Species' : 'A–Z'}
            </button>
          ))}
        </div>

        <button
          onClick={() => setExpandAll(v => !v)}
          className="px-3 py-2 border border-gray-300 text-xs font-bold text-gray-600 hover:bg-gray-50 transition-colors bg-white"
        >
          {expandAll ? 'Collapse All' : 'Expand All'}
        </button>
      </div>

      {/* ── Tree ── */}
      <div className="flex flex-col gap-2">
        {sortedFamilies.map((family, idx) => {
          // Family-level filter: does the family name match or does it have genus/species matches?
          if (dq) {
            const familyMatches = family.name.toLowerCase().includes(dq);
            const hasMatch = familyMatches || family.genera.some(g =>
              g.name.toLowerCase().includes(dq) ||
              g.species.some(s =>
                s.scientific_name.toLowerCase().includes(dq) ||
                s.common_name?.toLowerCase().includes(dq)
              )
            );
            if (!hasMatch) return null;
          }

          return (
            <FamilyCard
              key={family.name}
              family={family}
              colorIdx={idx}
              highlight={query}
              globalOpen={expandAll}
            />
          );
        })}

        {/* ── Unclassified card ── */}
        {!dq && unclassifiedSpecies > 0 && (
          <div className="border border-gray-200 rounded-sm overflow-hidden bg-white shadow-sm opacity-70">
            <div className="w-full flex items-center gap-3 px-4 py-3 border-b border-gray-100 text-left">
              <div className="w-1 self-stretch rounded-full shrink-0" style={{ background: '#94a3b8' }} />
              <span className="text-sm font-bold tracking-wide text-gray-500 flex-1 italic">Unclassified</span>
              <div className="flex items-center gap-3 text-xs text-gray-400">
                <span>—</span>
                <span>{unclassifiedSpecies} species</span>
                <span
                  className="text-[10px] font-bold px-1.5 py-0.5 rounded-full min-w-[22px] text-center leading-none text-white"
                  style={{ background: '#94a3b8' }}
                >
                  {unclassifiedProteins}
                </span>
              </div>
            </div>
          </div>
        )}

        {dq && sortedFamilies.every(f =>
          !f.name.toLowerCase().includes(dq) &&
          !f.genera.some(g =>
            g.name.toLowerCase().includes(dq) ||
            g.species.some(s =>
              s.scientific_name.toLowerCase().includes(dq) ||
              s.common_name?.toLowerCase().includes(dq)
            )
          )
        ) && (
          <div className="p-8 text-center border border-gray-200 bg-white text-gray-500 text-sm italic">
            No results for "<strong>{query}</strong>"
          </div>
        )}
      </div>

      {/* ── Footer note ── */}
      <p className="text-xs text-gray-400 italic border-t border-gray-100 pt-3">
        Taxonomy hierarchy reflects NCBI classification: Family → Genus → Species.
        Protein counts include all reviewed and unreviewed UniProt entries in ToxINsight.
        This is a <strong>taxonomic classification</strong>, not a phylogenetic tree.
      </p>

      {/* ── Legend ── */}
      <div className="mt-4">
        <Legend items={TAXONOMY_LEGEND_ITEMS} />
      </div>
    </div>
  );
}
