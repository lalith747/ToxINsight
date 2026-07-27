import { useParams, Link } from 'react-router-dom';
import { useProtein } from '../api/queries/useProtein';
import AnalysisPanel from '../components/protein/AnalysisPanel';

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
            Structure and Structural Features: {protein.uniprot_id}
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
    </div>
  );
}
