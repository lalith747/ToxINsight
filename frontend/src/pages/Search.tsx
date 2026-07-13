import { useState } from 'react';
import { useSearchParams, Link, useNavigate } from 'react-router-dom';
import { useSearch, type SearchFilters } from '../api/queries/useSearch';
import { InfoTile } from '../components/ui/InfoTile';
import SearchFiltersForm from '../components/search/SearchFiltersForm';
import BulkExportWidget from '../components/search/BulkExportWidget';

const PAGE_SIZE = 20;

export default function Search() {
  const [searchParams, setSearchParams] = useSearchParams();
  const navigate = useNavigate();
  const [selectedProteins, setSelectedProteins] = useState<number[]>([]);

  const handleSelect = (id: number) => {
    setSelectedProteins(prev => {
      if (prev.includes(id)) return prev.filter(pId => pId !== id);
      if (prev.length >= 2) return [prev[1], id];
      return [...prev, id];
    });
  };

  // Extract pagination
  const pageParam = searchParams.get('page');
  const currentPage = pageParam ? parseInt(pageParam, 10) : 1;
  const skip = (currentPage - 1) * PAGE_SIZE;

  // Extract filters from URL
  const filters: SearchFilters = {};
  if (searchParams.get('q')) filters.q = searchParams.get('q')!;
  if (searchParams.get('species_id')) filters.species_id = parseInt(searchParams.get('species_id')!, 10);
  if (searchParams.get('protein_family')) filters.protein_family = searchParams.get('protein_family')!;
  if (searchParams.get('taxonomic_family')) filters.taxonomic_family = searchParams.get('taxonomic_family')!;
  if (searchParams.get('has_experimental_structure') === 'true') filters.has_experimental_structure = true;
  if (searchParams.get('min_mw')) filters.min_mw = parseFloat(searchParams.get('min_mw')!);
  if (searchParams.get('max_mw')) filters.max_mw = parseFloat(searchParams.get('max_mw')!);

  // Fetch search results
  const { data: results, isPending, isError, error, isFetching } = useSearch(filters, skip, PAGE_SIZE);

  const handlePageChange = (newPage: number) => {
    const newParams = new URLSearchParams(searchParams);
    newParams.set('page', newPage.toString());
    setSearchParams(newParams);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <div className="flex flex-col md:flex-row gap-4 h-full min-h-[calc(100vh-8rem)]">
      
      {/* Left Sidebar Filters */}
      <div className="w-full md:w-64 lg:w-72 flex-shrink-0">
        <InfoTile title="Search Filters" headerClassName="bg-[#f0f0f0] text-gray-800 border-b border-gray-300">
          <SearchFiltersForm />
        </InfoTile>
        
        <BulkExportWidget filters={filters} />
      </div>

      {/* Main Content Results */}
      <div className="flex-1">
        <InfoTile title={`Results ${results ? `(${results.total.toLocaleString()} total)` : ''}`}>
          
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
                  <th className="p-2 border-r border-blue-800 w-10 text-center">Compare</th>
                  <th className="p-2 border-r border-blue-800">UniProt ID</th>
                  <th className="p-2 border-r border-gray-300">Name</th>
                  <th className="p-2 border-r border-gray-300">Species</th>
                  <th className="p-2 border-r border-gray-300">Family</th>
                  <th className="p-2 text-right">Length (AA)</th>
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
                        onChange={() => handleSelect(protein.id)}
                      />
                    </td>
                    <td className="p-2 border-r border-gray-300 font-mono text-xs">
                      <Link to={`/proteins/${protein.uniprot_id}`} className="text-blue-600 hover:underline font-bold">
                        {protein.uniprot_id}
                      </Link>
                    </td>
                    <td className="p-2 border-r border-gray-300">
                      <Link to={`/proteins/${protein.uniprot_id}`} className="text-blue-600 hover:underline">
                        {protein.name}
                      </Link>
                    </td>
                    <td className="p-2 border-r border-gray-300 italic">{protein.species.scientific_name}</td>
                    <td className="p-2 border-r border-gray-300 text-xs">{protein.family.name}</td>
                    <td className="p-2 text-right font-medium">{protein.length}</td>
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

      {/* Floating Compare Button */}
      {selectedProteins.length > 0 && (
        <div className="fixed bottom-8 right-8 z-50 bg-white border-2 border-[var(--color-primary)] shadow-xl p-4 flex flex-col items-center gap-3 animate-in fade-in slide-in-from-bottom-4">
          <div className="text-sm font-bold text-[var(--color-primary)]">
            {selectedProteins.length} / 2 Proteins Selected
          </div>
          <button 
            disabled={selectedProteins.length !== 2}
            onClick={() => navigate(`/compare?id1=${selectedProteins[0]}&id2=${selectedProteins[1]}`)}
            className="bg-[var(--color-primary)] text-white px-6 py-2 text-sm font-bold hover:bg-blue-900 transition-colors disabled:opacity-50 disabled:cursor-not-allowed w-full"
          >
            Compare Selected
          </button>
        </div>
      )}

    </div>
  );
}
