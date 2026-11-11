import { useParams, Link } from 'react-router-dom';
import { useProtein } from '../api/queries/useProtein';
import AnalysisPanel from '../components/protein/AnalysisPanel';
import Legend, { type LegendItem } from '../components/ui/Legend';

const ANALYSIS_PAGE_LEGEND_ITEMS: LegendItem[] = [
  { type: 'symbol', label: '✓ completed', description: 'Analysis job ran successfully and results are available.' },
  { type: 'symbol', label: '✕ failed', description: 'Analysis job ran but returned no results, or an error occurred.' },
  { type: 'symbol', label: '— not started', description: 'Analysis has not been triggered for this protein yet.' },
  { type: 'term', label: 'Binding Pocket', description: 'A cavity on the protein\'s 3D surface that could potentially bind a small molecule or drug.' },
  { type: 'term', label: 'Drug-Score', description: 'A composite score (DoGSiteScorer) estimating how likely a binding pocket is to accommodate a drug-like molecule effectively. Higher is more druggable.' },
  { type: 'term', label: 'Structural Motif', description: 'A recurring 3D shape or pattern within a protein\'s structure, often associated with a specific biological function.' },
  { type: 'term', label: 'E-value', description: 'A statistical measure of how likely a structural or sequence match occurred by random chance. Lower values mean a more significant, trustworthy match (e.g. 1e-5 is stronger than 0.1).' },
  { type: 'term', label: 'Probability (Foldseek)', description: 'A calibrated confidence score (0–1) that a structural hit is a genuine match rather than noise. Often saturates at 1.000 for strong hits — not the most useful column for comparing top results. Use Seq. Identity and E-value to differentiate among high-confidence hits.' },
  { type: 'term', label: 'Seq. Identity', description: 'The percentage of aligned residues that are exactly identical between the query protein and the matched structure. More useful than Probability for ranking top-tier Foldseek hits.' },
];

export default function ProteinAnalysisPage() {
  const { id: uniprot_id } = useParams<{ id: string }>();
  const { data: protein, isPending, isError, error } = useProtein(uniprot_id);

  if (isPending) {
    return (
      <div className="flex items-center justify-center min-h-[50vh]">
        <div className="flex flex-col items-center gap-3 text-gray-500">
          <div className="spinner" style={{ width: 32, height: 32, borderWidth: 3 }} />
          <p className="text-sm font-semibold">Loading protein data...</p>
        </div>
      </div>
    );
  }

  if (isError || !protein) {
    return (
      <div className="p-8">
        <div className="bg-red-50 border border-red-300 p-4 text-red-700 font-semibold mb-4">
          Error loading protein: {(error as any)?.message || 'Not found'}
        </div>
        <Link to={`/proteins/${uniprot_id}`} className="text-[var(--color-primary)] hover:underline">
          &larr; Back to {uniprot_id} Overview
        </Link>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-6">
      <div className="bg-white border-b border-gray-200 px-6 py-4 flex items-center justify-between">
        <div>
          <Link to={`/proteins/${protein.uniprot_id}`} className="text-sm text-gray-500 hover:text-[var(--color-primary)] hover:underline mb-1 inline-block">
            &larr; Back to Protein Overview
          </Link>
          <h1 className="text-xl font-bold text-gray-900">
            Structural Features: {protein.uniprot_id}
          </h1>
          <p className="text-xs text-gray-500 mt-1">{protein.name}</p>
        </div>
      </div>

      <div className="px-6 pb-8">
        <AnalysisPanel 
          proteinId={protein.id} 
          uniprotId={protein.uniprot_id} 
          taxonId={protein.species?.taxonomy_id}
        />
      </div>

      <div className="px-6 pb-8">
        <Legend items={ANALYSIS_PAGE_LEGEND_ITEMS} />
      </div>
    </div>
  );
}
