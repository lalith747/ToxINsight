
import { useStructureMetadata } from '../../api/queries/useStructureMetadata';

interface Props {
  pdbId?: string | null;
}

export default function StructureMetadata({ pdbId }: Props) {
  const { data, isPending, isError } = useStructureMetadata(pdbId);

  if (!pdbId) return null;
  if (isPending) return <div className="p-4 text-sm text-gray-500 animate-pulse border-t border-gray-200 mt-4">Loading RCSB metadata for {pdbId}...</div>;
  if (isError || !data) return null; // Silently fail if not found or error

  const citation = data.rcsb_primary_citation;
  const method = data.exptl?.[0]?.method;
  const resolution = data.rcsb_entry_info?.resolution_combined?.[0];
  const depositionDate = data.rcsb_accession_info?.deposit_date;
  const weight = data.rcsb_entry_info?.molecular_weight;

  return (
    <div className="mt-4 border-t border-gray-200 pt-4">
      <h4 className="font-bold text-xs text-[var(--color-primary)] uppercase tracking-wider mb-2">Structure Details ({pdbId})</h4>
      <div className="text-sm text-gray-800 grid grid-cols-2 gap-2 mb-4">
        {method && <div><span className="font-bold text-gray-600">Method:</span> {method}</div>}
        {resolution && <div><span className="font-bold text-gray-600">Resolution:</span> {resolution.toFixed(2)} Å</div>}
        {depositionDate && <div><span className="font-bold text-gray-600">Deposited:</span> {new Date(depositionDate).toLocaleDateString()}</div>}
        {weight && <div><span className="font-bold text-gray-600">Weight:</span> {(weight / 1000).toFixed(1)} kDa</div>}
      </div>

      {citation && (
        <>
          <h4 className="font-bold text-xs text-[var(--color-primary)] uppercase tracking-wider mb-2">Primary Publication</h4>
          <div className="text-sm text-gray-800 bg-gray-50 p-3 border border-gray-200 mb-2">
            <div className="font-bold text-gray-900 mb-1">{citation.title}</div>
            <div className="italic text-gray-600 text-xs mb-2 leading-relaxed">
              {citation.rcsb_authors?.join(', ')}
            </div>
            <div className="flex items-center gap-2 flex-wrap">
              <span className="font-medium text-gray-700">{citation.journal_abbrev} {citation.year ? `(${citation.year})` : ''}</span>
              {citation.pdbx_database_id_doi && (
                <a href={`https://doi.org/${citation.pdbx_database_id_doi}`} target="_blank" rel="noreferrer" className="text-blue-600 hover:underline text-xs bg-blue-50 px-2 py-0.5 rounded border border-blue-100">
                  DOI
                </a>
              )}
              {citation.pdbx_database_id_pubmed && (
                <a href={`https://pubmed.ncbi.nlm.nih.gov/${citation.pdbx_database_id_pubmed}`} target="_blank" rel="noreferrer" className="text-blue-600 hover:underline text-xs bg-blue-50 px-2 py-0.5 rounded border border-blue-100">
                  PMID: {citation.pdbx_database_id_pubmed}
                </a>
              )}
            </div>
          </div>
        </>
      )}
    </div>
  );
}
