import { useSearchParams, Link } from 'react-router-dom';
import { useCompareSummary, useCompareSequence, useSuperimpose } from '../api/queries/useCompare';
import { InfoTile } from '../components/ui/InfoTile';
import PropertyRadarChart from '../components/compare/PropertyRadarChart';
import SequenceAlignment from '../components/compare/SequenceAlignment';
import SideBySideMolstar from '../components/compare/SideBySideMolstar';
import { ChevronRight } from 'lucide-react';
import Legend, { type LegendItem } from '../components/ui/Legend';

const COMPARE_LEGEND_ITEMS: LegendItem[] = [
  { type: 'symbol', label: 'SWISS-PROT', description: 'Manually curated UniProt entry — highest reliability.' },
  { type: 'symbol', label: 'TREMBL', description: 'Computationally annotated UniProt entry — not manually reviewed.' },
  { type: 'term', label: 'Radar Chart', description: 'A visual comparison of multiple normalised physicochemical properties at once, shown as two overlapping polygon shapes. Larger area = higher overall values.' },
  { type: 'term', label: 'Sequence Alignment', description: 'Needleman-Wunsch global pairwise alignment — aligns two full sequences end-to-end, penalising gaps. Best for comparing closely related proteins of similar length.' },
  { type: 'term', label: 'pI', description: 'Isoelectric Point — the pH at which the protein carries no net electrical charge.' },
  { type: 'term', label: 'GRAVY', description: 'Grand Average of Hydropathy — positive values indicate a more hydrophobic protein.' },
];

const P1_COLOR = '#2563eb';
const P2_COLOR = '#ea580c';



export default function ComparePage() {
  const [searchParams] = useSearchParams();
  const id1Param = searchParams.get('id1');
  const id2Param = searchParams.get('id2');

  const id1 = id1Param ? parseInt(id1Param, 10) : undefined;
  const id2 = id2Param ? parseInt(id2Param, 10) : undefined;

  const { data: summary, isPending: summaryPending, isError: summaryError } = useCompareSummary(id1, id2);
  const { data: sequence, isPending: sequencePending, isError: sequenceError } = useCompareSequence(id1, id2);
  const { data: superimpose, isPending: superimposePending } = useSuperimpose(id1, id2);

  if (!id1 || !id2) {
    return (
      <div className="p-8 text-center bg-white border border-gray-300">
        <h2 className="text-xl font-bold mb-4">Pairwise Toxin Comparison</h2>
        <p className="text-gray-600 mb-6">Select two proteins from the Search page to compare them side-by-side.</p>
        <Link to="/search" className="bg-[var(--color-primary)] text-white px-4 py-2 font-bold hover:bg-blue-900 transition-colors">
          Go to Search
        </Link>
      </div>
    );
  }

  if (summaryPending || sequencePending) {
    return <div className="p-8 text-center text-gray-500 font-bold bg-white border border-gray-300">LOADING COMPARISON...</div>;
  }

  if (summaryError || sequenceError || !summary || !sequence) {
    return <div className="p-8 text-center text-red-500 font-bold bg-white border border-gray-300">Error loading comparison data.</div>;
  }

  const p1 = summary.p1_data;
  const p2 = summary.p2_data;
  const fmt = (v: number | null, d = 2) => v != null ? v.toFixed(d) : 'N/A';

  return (
    <div className="flex flex-col gap-4">

      {/* Breadcrumbs */}
      <div className="flex items-center gap-2 text-sm text-gray-600 font-medium">
        <Link to="/search" className="hover:text-[var(--color-primary)] hover:underline">Search</Link>
        <ChevronRight className="w-4 h-4" />
        <span className="text-gray-900 font-bold">Pairwise Toxin Comparison: {p1.uniprot_id} vs {p2.uniprot_id}</span>
      </div>

      {/* ─── PROTEIN HEADER CARDS ─── */}
      <div className="grid grid-cols-2 gap-0 border border-gray-200 overflow-hidden">
        {/* Labels row */}
        <div className="px-5 py-3 text-white font-bold text-base" style={{ background: P1_COLOR }}>
          <Link to={`/proteins/${p1.uniprot_id}`} className="hover:underline opacity-90 hover:opacity-100">
            {p1.name}
          </Link>
          <div className="text-xs font-mono opacity-75 mt-0.5">{p1.uniprot_id}</div>
        </div>
        <div className="px-5 py-3 text-white font-bold text-base" style={{ background: P2_COLOR }}>
          <Link to={`/proteins/${p2.uniprot_id}`} className="hover:underline opacity-90 hover:opacity-100">
            {p2.name}
          </Link>
          <div className="text-xs font-mono opacity-75 mt-0.5">{p2.uniprot_id}</div>
        </div>

        {/* Quick stats grid */}
        <div className="px-4 py-3 text-sm grid grid-cols-[auto_1fr] gap-x-4 gap-y-1.5 border-r border-gray-200">
          {[
            ['Species', p1.species],
            ['Family', p1.family],
            ['Length', `${p1.sequence_length} AA`],
            ['Mass', `${fmt(p1.mass, 1)} Da`],
            ['pI', fmt(p1.isoelectric_point)],
          ].map(([k, v]) => (
            <><span key={`k-${k}`} className="text-gray-500 font-semibold">{k}</span><span key={`v-${k}`} className="italic text-gray-800">{v}</span></>
          ))}
        </div>
        <div className="px-4 py-3 text-sm grid grid-cols-[auto_1fr] gap-x-4 gap-y-1.5">
          {[
            ['Species', p2.species],
            ['Family', p2.family],
            ['Length', `${p2.sequence_length} AA`],
            ['Mass', `${fmt(p2.mass, 1)} Da`],
            ['pI', fmt(p2.isoelectric_point)],
          ].map(([k, v]) => (
            <><span key={`k-${k}`} className="text-gray-500 font-semibold">{k}</span><span key={`v-${k}`} className="italic text-gray-800">{v}</span></>
          ))}
        </div>
      </div>

      {/* ─── RADAR CHART (FULL WIDTH) ─── */}
      <InfoTile title="Physicochemical Property Comparison">
        <PropertyRadarChart p1={p1} p2={p2} />
      </InfoTile>

      {/* ─── 3D STRUCTURES (FULL WIDTH) ─── */}
      <InfoTile title="3D Structural Comparison">
        <SideBySideMolstar
          id1={id1!}
          id2={id2!}
          structureId1={p1.structure_id}
          structureId2={p2.structure_id}
          format1={p1.structure_format || 'pdb'}
          format2={p2.structure_format || 'pdb'}
          uniprotId1={p1.uniprot_id}
          uniprotId2={p2.uniprot_id}
          name1={p1.name}
          name2={p2.name}
          superimposeData={superimpose}
          superimposePending={superimposePending}
        />
      </InfoTile>

      {/* ─── SEQUENCE ALIGNMENT ─── */}
      <InfoTile title={`Global Sequence Alignment — Identity: ${sequence.identity_percent.toFixed(1)}%`}>
        <SequenceAlignment
          seq1={sequence.seq1_aligned}
          seq2={sequence.seq2_aligned}
          match={sequence.match_string}
          name1={p1.uniprot_id}
          name2={p2.uniprot_id}
        />
      </InfoTile>
      <Legend items={COMPARE_LEGEND_ITEMS} />
    </div>
  );
}
