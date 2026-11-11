import { useState } from 'react';
import { useSearchParams, Link, useNavigate } from 'react-router-dom';
import { Dna, Bookmark, BookmarkCheck, Download } from 'lucide-react';
import { useSearch, type SearchFilters } from '../api/queries/useSearch';
import { InfoTile } from '../components/ui/InfoTile';
import SearchFiltersForm from '../components/search/SearchFiltersForm';
import Legend, { type LegendItem } from '../components/ui/Legend';
import { useWorkspace } from '../context/WorkspaceContext';

const SEARCH_LEGEND_ITEMS: LegendItem[] = [
  { type: 'symbol', label: 'SWISS-PROT', description: 'Manually curated entry — highest reliability, reviewed by UniProt experts.' },
  { type: 'symbol', label: 'TREMBL', description: 'Computationally annotated entry — not manually reviewed; treat data with more caution.' },
  { type: 'term', label: 'UniProt ID', description: 'A unique identifier assigned by UniProt to every protein entry (e.g. P00720).' },
  { type: 'term', label: 'Family', description: 'The toxin structural/functional classification (e.g. PLA2, 3FTx) — not to be confused with Taxonomic Family.' },
  { type: 'term', label: 'Length (AA)', description: 'Number of amino acid residues in the full protein sequence.' },
  { type: 'term', label: 'Protein Family', description: 'Classification by toxin structure/function (e.g. PLA2, 3FTx). Not to be confused with Taxonomic Family.' },
  { type: 'term', label: 'Taxonomic Family', description: 'Classification by the snake species\' evolutionary lineage (e.g. Elapidae, Viperidae). Not to be confused with Protein Family.' },
];

const COUNT_OPTIONS = [25, 50, 75, 100] as const;
const COUNT_ALL = 500; // 'All' sentinel — backend caps at 500

export default function Search() {
  const [searchParams, setSearchParams] = useSearchParams();
  const navigate = useNavigate();
  const [selectedProteins, setSelectedProteins] = useState<number[]>([]);
  // Track uniprot_ids alongside IDs so exports work across pages
  const [selectedMeta, setSelectedMeta] = useState<{ id: number; uniprot_id: string }[]>([]);
  const [pageSize, setPageSize] = useState<number>(25);
  const { saveProtein, removeProtein, isSaved } = useWorkspace();

  const handleSelect = (id: number, uniprot_id: string) => {
    setSelectedProteins(prev => {
      if (prev.includes(id)) {
        setSelectedMeta(m => m.filter(x => x.id !== id));
        return prev.filter(pId => pId !== id);
      }
      setSelectedMeta(m => [...m, { id, uniprot_id }]);
      return [...prev, id];
    });
  };

  // Extract pagination
  const pageParam = searchParams.get('page');
  const currentPage = pageParam ? parseInt(pageParam, 10) : 1;
  const skip = (currentPage - 1) * pageSize;

  // Extract filters from URL
  const filters: SearchFilters = {};
  if (searchParams.get('q')) filters.q = searchParams.get('q')!;
  if (searchParams.get('species_id')) filters.species_id = parseInt(searchParams.get('species_id')!, 10);
  if (searchParams.get('protein_family')) filters.protein_family = searchParams.get('protein_family')!;
  if (searchParams.get('taxonomic_family')) filters.taxonomic_family = searchParams.get('taxonomic_family')!;
  if (searchParams.get('has_experimental_structure') === 'true') filters.has_experimental_structure = true;
  if (searchParams.get('reviewed_only') === 'true') filters.reviewed_only = true;
  if (searchParams.get('min_length')) filters.min_length = parseInt(searchParams.get('min_length')!, 10);
  if (searchParams.get('max_length')) filters.max_length = parseInt(searchParams.get('max_length')!, 10);

  // Fetch search results
  const { data: results, isPending, isError, error, isFetching } = useSearch(filters, skip, pageSize);

  const handlePageChange = (newPage: number) => {
    const newParams = new URLSearchParams(searchParams);
    newParams.set('page', newPage.toString());
    setSearchParams(newParams);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const handleExport = async (format: 'fasta' | 'csv') => {
    const uniprot_ids = selectedMeta.map(m => m.uniprot_id);
    if (uniprot_ids.length === 0) return;

    try {
      const baseUrl = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';
      const response = await fetch(`${baseUrl}/downloads/${format}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ uniprot_ids }),
      });
      if (!response.ok) {
        const errText = await response.text();
        console.error('Export error:', errText);
        alert(`Export failed (${response.status}). Please try again.`);
        return;
      }
      const blob = await response.blob();
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `toxinsight_${uniprot_ids.length}_proteins.${format === 'fasta' ? 'fasta' : 'csv'}`;
      document.body.appendChild(a);
      a.click();
      window.URL.revokeObjectURL(url);
      document.body.removeChild(a);
    } catch (err) {
      console.error(`Failed to export ${format}:`, err);
      alert(`Export failed. Check your connection and try again.`);
    }
  };

  return (
    <div className="flex flex-col md:flex-row gap-4 h-full min-h-[calc(100vh-8rem)]">
      
      {/* Left Sidebar Filters */}
      <div className="w-full md:w-64 lg:w-72 flex-shrink-0">
        <InfoTile title="Search Filters" headerClassName="bg-[#f0f0f0] text-gray-800 border-b border-gray-300">
          <SearchFiltersForm />
        </InfoTile>
        
        <Legend items={SEARCH_LEGEND_ITEMS} />
      </div>

      {/* Main Content Results */}
      <div className="flex-1">
        <InfoTile title={`Results ${results ? `(${results.total.toLocaleString()} total)` : ''}`}>

          {/* Count selector + Select All row */}
          <div className="flex items-center justify-between gap-3 mb-3 pb-3 border-b border-gray-200 flex-wrap">
            {/* Count buttons */}
            <div className="flex items-center gap-1">
              <span className="text-xs text-gray-500 font-medium mr-1">Show:</span>
              {COUNT_OPTIONS.map(n => (
                <button
                  key={n}
                  onClick={() => { setPageSize(n); setSelectedProteins([]); setSelectedMeta([]); }}
                  className={`px-2.5 py-1 text-xs font-bold border transition-colors ${
                    pageSize === n
                      ? 'bg-[var(--color-primary)] text-white border-[var(--color-primary)]'
                      : 'bg-white text-gray-600 border-gray-300 hover:border-[var(--color-primary)] hover:text-[var(--color-primary)]'
                  }`}
                >
                  {n}
                </button>
              ))}
              <button
                onClick={() => { setPageSize(COUNT_ALL); setSelectedProteins([]); setSelectedMeta([]); }}
                className={`px-2.5 py-1 text-xs font-bold border transition-colors ${
                  pageSize === COUNT_ALL
                    ? 'bg-[var(--color-primary)] text-white border-[var(--color-primary)]'
                    : 'bg-white text-gray-600 border-gray-300 hover:border-[var(--color-primary)] hover:text-[var(--color-primary)]'
                }`}
              >
                All
              </button>
            </div>

            {/* Select All */}
            <button
              disabled={!results || results.items.length === 0}
              onClick={() => {
                if (!results) return;
                const pageIds = results.items.map(p => p.id);
                setSelectedProteins(prev => {
                  const merged = [...prev];
                  pageIds.forEach(id => { if (!merged.includes(id)) merged.push(id); });
                  return merged;
                });
                setSelectedMeta(prev => {
                  const merged = [...prev];
                  results.items.forEach(p => {
                    if (!merged.find(x => x.id === p.id)) merged.push({ id: p.id, uniprot_id: p.uniprot_id });
                  });
                  return merged;
                });
              }}
              className="text-xs font-bold border px-3 py-1 transition-colors border-[var(--color-primary)] text-[var(--color-primary)] hover:bg-[var(--color-primary)] hover:text-white disabled:opacity-30 disabled:cursor-not-allowed"
            >
              Select All ({results?.items.length ?? 0})
            </button>
          </div>
          
          {isError && (
            <div className="p-4 border border-red-500 bg-red-50 text-red-700 font-bold mb-4">
              Error fetching results: {error?.message}
            </div>
          )}

          <div className="overflow-x-auto relative">
            {isFetching && (
              <div className="absolute inset-0 bg-white/50 backdrop-blur-[1px] flex items-center justify-center z-10 border border-gray-200">
                <span className="text-gray-600 font-bold text-sm tracking-wide bg-white px-4 py-2 border border-gray-300 shadow-sm">LOADING...</span>
              </div>
            )}
            
            <table className="w-full text-left text-sm text-gray-700 border-collapse">
              <thead className="bg-[var(--color-primary)] text-white border-b border-gray-300 font-bold">
                <tr>
                  <th className="p-2 border-r border-blue-800 w-10 text-center">Select</th>
                  <th className="p-2 border-r border-blue-800">UniProt ID</th>
                  <th className="p-2 border-r border-gray-300">Name</th>
                  <th className="p-2 border-r border-gray-300">Species</th>
                  <th className="p-2 border-r border-gray-300">Family</th>
                  <th className="p-2 border-r border-gray-300 text-right">Length (AA)</th>
                  <th className="p-2 w-10 text-center" title="Save to Workspace">Save</th>
                </tr>
              </thead>
              <tbody>
                {(!results || results.items.length === 0) && !isPending && !isError && (
                  <tr>
                    <td colSpan={5} className="p-8 text-center text-gray-500 italic">No proteins match your search criteria.</td>
                  </tr>
                )}
                {results?.items.map((protein) => (
                  <tr key={protein.id} className={`border-b border-gray-200 transition-colors ${selectedProteins.includes(protein.id) ? 'bg-blue-50' : 'hover:bg-gray-50'}`}>
                    <td className="p-2 border-r border-gray-300 text-center">
                      <input 
                        type="checkbox" 
                        className="cursor-pointer"
                        checked={selectedProteins.includes(protein.id)}
                        onChange={() => handleSelect(protein.id, protein.uniprot_id)}
                      />
                    </td>
                    <td className="p-2 border-r border-gray-300 font-mono text-xs flex flex-col gap-1 items-start">
                      <Link to={`/proteins/${protein.uniprot_id}`} className="text-blue-600 hover:underline font-bold">
                        {protein.uniprot_id}
                      </Link>
                      {protein.reviewed ? (
                        <span className="bg-green-100 text-green-800 text-[10px] px-1.5 py-0.5 rounded font-bold uppercase border border-green-200">Swiss-Prot</span>
                      ) : (
                        <span className="bg-yellow-100 text-yellow-800 text-[10px] px-1.5 py-0.5 rounded font-bold uppercase border border-yellow-200">TrEMBL</span>
                      )}
                    </td>
                    <td className="p-2 border-r border-gray-300">
                      <Link to={`/proteins/${protein.uniprot_id}`} className="text-blue-600 hover:underline">
                        {protein.name}
                      </Link>
                    </td>
                    <td className="p-2 border-r border-gray-300 italic">{protein.species.scientific_name}</td>
                    <td className="p-2 border-r border-gray-300 text-xs">{protein.family.name}</td>
                    <td className="p-2 border-r border-gray-300 text-right font-medium">{protein.length}</td>
                    <td className="p-2 text-center">
                      <button
                        onClick={() => {
                          if (isSaved(protein.id)) {
                            removeProtein(protein.id, 'default');
                          } else {
                            saveProtein({
                              id: protein.id,
                              uniprot_id: protein.uniprot_id,
                              name: protein.name,
                              species_scientific_name: protein.species.scientific_name,
                              family_name: protein.family.name,
                              family_code: protein.family.code,
                              sequence_length: protein.length,
                            });
                          }
                        }}
                        title={isSaved(protein.id) ? 'Remove from Workspace' : 'Save to Workspace'}
                        className={`p-1 rounded transition-colors ${
                          isSaved(protein.id)
                            ? 'text-[var(--color-primary)] hover:text-red-500'
                            : 'text-gray-300 hover:text-[var(--color-primary)]'
                        }`}
                      >
                        {isSaved(protein.id)
                          ? <BookmarkCheck className="w-4 h-4" />
                          : <Bookmark className="w-4 h-4" />}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Pagination Controls */}
          {results && results.pages > 1 && (
            <div className="flex justify-between items-center mt-4 pt-4 border-t border-gray-300">
              <button 
                disabled={results.page <= 1}
                onClick={() => handlePageChange(results.page - 1)}
                className="bg-white border border-gray-300 px-4 py-1 text-sm font-bold text-gray-700 disabled:opacity-50 disabled:cursor-not-allowed hover:bg-gray-100 transition-colors"
              >
                Previous
              </button>
              <span className="text-sm text-gray-600 font-medium">
                Page {results.page} of {results.pages}
              </span>
              <button 
                disabled={results.page >= results.pages}
                onClick={() => handlePageChange(results.page + 1)}
                className="bg-white border border-gray-300 px-4 py-1 text-sm font-bold text-gray-700 disabled:opacity-50 disabled:cursor-not-allowed hover:bg-gray-100 transition-colors"
              >
                Next
              </button>
            </div>
          )}

        </InfoTile>
      </div>

      {/* Floating Action Panel */}
      {selectedProteins.length > 0 && (
        <div className="fixed bottom-8 right-8 z-50 bg-white border-2 border-[var(--color-primary)] shadow-xl p-4 flex flex-col items-center gap-3 animate-in fade-in slide-in-from-bottom-4">
          <div className="text-sm font-bold text-[var(--color-primary)]">
            {selectedProteins.length} Protein{selectedProteins.length > 1 ? 's' : ''} Selected
          </div>
          <button 
            disabled={selectedProteins.length !== 2}
            onClick={() => navigate(`/compare?id1=${selectedProteins[0]}&id2=${selectedProteins[1]}`)}
            className="bg-white border border-[var(--color-primary)] text-[var(--color-primary)] px-6 py-2 text-sm font-bold hover:bg-blue-50 transition-colors disabled:opacity-40 disabled:cursor-not-allowed w-full"
          >
            Pairwise Toxin Comparison {selectedProteins.length === 2 ? '(2)' : '— pick 2'}
          </button>
          <button 
            disabled={selectedProteins.length < 2}
            onClick={() => navigate(`/msa?ids=${selectedProteins.join(',')}`)}
            className="bg-[var(--color-primary)] text-white px-6 py-2 text-sm font-bold hover:bg-blue-900 transition-colors disabled:opacity-40 disabled:cursor-not-allowed w-full flex items-center justify-center gap-2"
          >
            <Dna className="w-4 h-4" />
            Align Selected ({selectedProteins.length})
          </button>
          <button
            onClick={() => { setSelectedProteins([]); setSelectedMeta([]); }}
            className="text-xs text-gray-400 hover:text-gray-600 underline"
          >
            Clear selection
          </button>
          <div className="border-t border-gray-200 w-full pt-2">
            <button
              onClick={() => {
                const toSave = results?.items.filter(p => selectedProteins.includes(p.id)) ?? [];
                toSave.forEach(p => saveProtein({
                  id: p.id,
                  uniprot_id: p.uniprot_id,
                  name: p.name,
                  species_scientific_name: p.species.scientific_name,
                  family_name: p.family.name,
                  family_code: p.family.code,
                  sequence_length: p.length,
                }));
              }}
              className="flex items-center justify-center gap-1.5 text-xs text-gray-500 hover:text-[var(--color-primary)] w-full py-1 transition-colors"
            >
              <Bookmark className="w-3.5 h-3.5" /> Save all to Workspace
            </button>
          </div>
          <div className="border-t border-gray-200 w-full pt-2 flex flex-col gap-1.5">
            <button
              onClick={() => handleExport('fasta')}
              className="w-full flex items-center justify-center gap-1.5 bg-[#1e2d3d] text-white py-1.5 px-3 text-xs font-bold hover:bg-[#2c3e50] transition-colors"
            >
              <Download className="w-3 h-3" /> Export FASTA ({selectedProteins.length})
            </button>
            <button
              onClick={() => handleExport('csv')}
              className="w-full flex items-center justify-center gap-1.5 bg-amber-500 text-white py-1.5 px-3 text-xs font-bold hover:bg-amber-600 transition-colors"
            >
              <Download className="w-3 h-3" /> Export CSV ({selectedProteins.length})
            </button>
          </div>
        </div>
      )}

    </div>
  );
}
