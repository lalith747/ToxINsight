import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAnalysisDashboard, type AnalysisDashboardItem } from '../api/queries/useAnalysisDashboard';
import Legend, { type LegendItem } from '../components/ui/Legend';

const ANALYSIS_LEGEND_ITEMS: LegendItem[] = [
  { type: 'symbol', label: '\u2713 completed', description: 'Analysis job ran successfully and results are available.' },
  { type: 'symbol', label: '\u2717 failed', description: 'Analysis job ran but returned no results, or an error occurred.' },
  { type: 'symbol', label: '\u2014 not started', description: 'Analysis has not been triggered for this protein yet.' },
  { type: 'term', label: 'Binding Pocket', description: 'A cavity on the protein\u2019s 3D surface that could potentially bind a small molecule or drug.' },
  { type: 'term', label: 'Drug-Score', description: 'A composite score (DoGSiteScorer) estimating how likely a binding pocket is to accommodate a drug-like molecule effectively. Higher is more druggable.' },
  { type: 'term', label: 'Structural Motif', description: 'A recurring 3D shape or pattern within a protein\u2019s structure, often associated with a specific biological function.' },
  { type: 'term', label: 'E-value', description: 'A statistical measure of how likely a structural or sequence match occurred by random chance. Lower values mean a more significant, trustworthy match (e.g. 1e-5 is stronger than 0.1).' },
  { type: 'term', label: 'Probability (Foldseek)', description: 'A calibrated confidence score (0\u20131) that a structural hit is a genuine match rather than noise. Often saturates at 1.000 for strong hits \u2014 not the most useful column for comparing top results. Use Seq. Identity and E-value to differentiate among high-confidence hits.' },
  { type: 'term', label: 'Seq. Identity', description: 'The percentage of aligned residues that are exactly identical between the query protein and the matched structure. More useful than Probability for ranking top-tier Foldseek hits.' },
];

function StatusBadge({ status, label }: { status: string; label: string }) {
  if (status === 'completed') {
    return <span className="badge-score bg-green-100 text-green-800" title="Analysis Completed">✓ {label}</span>;
  }
  if (status === 'pending') {
    return <span className="badge-score bg-yellow-100 text-yellow-800" title="Job Pending/Running">↻ {label}</span>;
  }
  if (status === 'failed') {
    return <span className="badge-score bg-red-100 text-red-800" title="Job Failed">✕ {label}</span>;
  }
  if (status === 'no_data') {
    return <span className="badge-score bg-gray-100 text-gray-500" title="Completed (No Data Found)">✓ No Data</span>;
  }
  return <span className="badge-score bg-gray-100 text-gray-500" title="Not Started">— {label}</span>;
}

export default function AnalysisHubPage() {
  const [page, setPage] = useState(1);
  const { data, isPending, isError } = useAnalysisDashboard(page, 50);
  const navigate = useNavigate();

  return (
    <div className="flex flex-col gap-6 w-full max-w-6xl mx-auto py-6">
      <div className="flex flex-col gap-2 px-4">
        <h1 className="text-2xl font-bold text-gray-900">Structure and Structural Features</h1>
        <p className="text-sm text-gray-600 max-w-3xl leading-relaxed">
          This page provides a comprehensive overview of all toxin entries, highlighting whether
          structural data, binding pockets, motifs, interactions, and ligands are available for each
          entry. Entries with available features can be further explored in detail, offering insights
          into structural similarities, ligand availability, and interaction networks. This hub serves
          as a quick reference for assessing reliability of structural information across the database.
        </p>
      </div>

      <div className="bg-white border border-gray-300 shadow-sm rounded overflow-hidden mx-4">
        <div className="overflow-x-auto">
          <table className="w-full text-left border-collapse text-sm">
            <thead>
              <tr className="bg-gray-50 border-b border-gray-300">
                <th className="px-4 py-3 font-semibold text-gray-700">Protein</th>
                <th className="px-4 py-3 font-semibold text-gray-700">Structure</th>
                <th className="px-4 py-3 font-semibold text-gray-700">Binding Pockets</th>
                <th className="px-4 py-3 font-semibold text-gray-700">Structural Motifs</th>
                <th className="px-4 py-3 font-semibold text-gray-700">Interactions</th>
                <th className="px-4 py-3 font-semibold text-gray-700">Ligands</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-200">
              {isPending && (
                <tr>
                  <td colSpan={6} className="px-4 py-12 text-center text-gray-500">
                    <div className="spinner mx-auto mb-3" />
                    Loading dashboard...
                  </td>
                </tr>
              )}
              {isError && (
                <tr>
                  <td colSpan={6} className="px-4 py-8 text-center text-red-500 font-medium">
                    Failed to load analysis dashboard.
                  </td>
                </tr>
              )}
              {data?.items.map((item: AnalysisDashboardItem) => (
                <tr 
                  key={item.protein_id} 
                  className="hover:bg-blue-50 cursor-pointer transition-colors"
                  onClick={() => navigate(`/proteins/${item.uniprot_id}/analysis`)}
                >
                  <td className="px-4 py-3">
                    <div className="font-mono text-xs font-bold text-[var(--color-primary)]">{item.uniprot_id}</div>
                    <div className="text-gray-900 line-clamp-1" title={item.name}>{item.name}</div>
                  </td>
                  <td className="px-4 py-3">
                    {item.has_structure ? (
                      <span className="badge-score bg-blue-100 text-blue-800">Yes</span>
                    ) : (
                      <span className="badge-score bg-gray-100 text-gray-500">No</span>
                    )}
                  </td>
                  <td className="px-4 py-3">
                    <StatusBadge status={item.has_structure ? item.pockets_status : 'unavailable'} label="Pockets" />
                  </td>
                  <td className="px-4 py-3">
                    <StatusBadge status={item.has_structure ? item.motifs_status : 'unavailable'} label="Motifs" />
                  </td>
                  <td className="px-4 py-3">
                    <StatusBadge status={item.interactions_status} label="Interactions" />
                  </td>
                  <td className="px-4 py-3">
                    <StatusBadge status={item.ligands_status} label="Ligands" />
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Pagination Controls */}
        {data && data.pages > 1 && (
          <div className="px-4 py-3 bg-gray-50 border-t border-gray-300 flex items-center justify-between">
            <span className="text-sm text-gray-600">
              Page {data.page} of {data.pages} ({data.total} proteins)
            </span>
            <div className="flex gap-2">
              <button
                className="btn-secondary text-xs px-3 py-1"
                disabled={page <= 1}
                onClick={() => setPage(p => p - 1)}
              >
                Previous
              </button>
              <button
                className="btn-secondary text-xs px-3 py-1"
                disabled={page >= data.pages}
                onClick={() => setPage(p => p + 1)}
              >
                Next
              </button>
            </div>
          </div>
        )}
      </div>
      <Legend items={ANALYSIS_LEGEND_ITEMS} />
    </div>
  );
}
