import React, { useState, useEffect } from 'react';
import { useSearchParams } from 'react-router-dom';
import { useSpeciesList, useProteinFamiliesList } from '../../api/queries/useSearch';
import { useTaxonomyFamilies } from '../../api/queries/useTaxonomy';
import SearchAutocomplete from './SearchAutocomplete';

export default function SearchFiltersForm() {
  const [searchParams, setSearchParams] = useSearchParams();
  
  // Local state for the form inputs
  const [q, setQ] = useState(searchParams.get('q') || '');
  const [speciesId, setSpeciesId] = useState(searchParams.get('species_id') || '');
  const [proteinFamily, setProteinFamily] = useState(searchParams.get('protein_family') || '');
  const [taxonomicFamily, setTaxonomicFamily] = useState(searchParams.get('taxonomic_family') || '');
  const [hasStructure, setHasStructure] = useState(searchParams.get('has_experimental_structure') === 'true');
  const [reviewedOnly, setReviewedOnly] = useState(searchParams.get('reviewed_only') === 'true');
  const [minLength, setMinLength] = useState(searchParams.get('min_length') || '');
  const [maxLength, setMaxLength] = useState(searchParams.get('max_length') || '');

  // Fetch dropdown data
  const { data: speciesList } = useSpeciesList();
  const { data: proteinFamilies } = useProteinFamiliesList();
  const { data: taxFamilies } = useTaxonomyFamilies();

  // Sync local state if URL changes externally (e.g. back button)
  useEffect(() => {
    setQ(searchParams.get('q') || '');
    setSpeciesId(searchParams.get('species_id') || '');
    setProteinFamily(searchParams.get('protein_family') || '');
    setTaxonomicFamily(searchParams.get('taxonomic_family') || '');
    setHasStructure(searchParams.get('has_experimental_structure') === 'true');
    setReviewedOnly(searchParams.get('reviewed_only') === 'true');
    setMinLength(searchParams.get('min_length') || '');
    setMaxLength(searchParams.get('max_length') || '');
  }, [searchParams]);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const newParams = new URLSearchParams();
    if (q) newParams.set('q', q);
    if (speciesId) newParams.set('species_id', speciesId);
    if (proteinFamily) newParams.set('protein_family', proteinFamily);
    if (taxonomicFamily) newParams.set('taxonomic_family', taxonomicFamily);
    if (hasStructure) newParams.set('has_experimental_structure', 'true');
    if (reviewedOnly) newParams.set('reviewed_only', 'true');
    if (minLength) newParams.set('min_length', minLength);
    if (maxLength) newParams.set('max_length', maxLength);
    
    // Always reset to page 1 on a new search
    newParams.set('page', '1');
    setSearchParams(newParams);
  };

  const handleClear = () => {
    setSearchParams(new URLSearchParams());
  };

  const inputClass = "w-full border border-gray-300 p-2 text-sm text-gray-800 bg-white focus:outline-none focus:border-blue-500 rounded-none";
  const labelClass = "block text-xs font-bold text-gray-600 uppercase tracking-wider mb-1 mt-4";

  return (
    <form onSubmit={handleSubmit} className="flex flex-col h-full">
      <div className="flex-1 overflow-y-auto pr-2">
        <label className="block text-xs font-bold text-gray-600 uppercase tracking-wider mb-1">Keyword</label>
        <SearchAutocomplete
          value={q}
          onChange={setQ}
          placeholder="Name, UniProt ID, etc."
          className={inputClass}
        />

        <label className={labelClass}>Protein Family</label>
        <select value={proteinFamily} onChange={e => setProteinFamily(e.target.value)} className={inputClass}>
          <option value="">Any</option>
          {proteinFamilies?.map(f => (
            <option key={f.code} value={f.code}>{f.name} ({f.code})</option>
          ))}
        </select>

        <label className={labelClass}>Taxonomic Family</label>
        <select value={taxonomicFamily} onChange={e => setTaxonomicFamily(e.target.value)} className={inputClass}>
          <option value="">Any</option>
          {taxFamilies?.map(tf => (
            <option key={tf.name} value={tf.name}>{tf.name}</option>
          ))}
        </select>

        <label className={labelClass}>Species</label>
        <select value={speciesId} onChange={e => setSpeciesId(e.target.value)} className={inputClass}>
          <option value="">Any</option>
          {speciesList?.map(s => (
            <option key={s.id} value={s.id}>{s.scientific_name}</option>
          ))}
        </select>

        <label className={labelClass}>Sequence Length (AA)</label>
        <div className="flex gap-2">
          <input type="number" placeholder="Min" value={minLength} onChange={e => setMinLength(e.target.value)} className={inputClass} />
          <input type="number" placeholder="Max" value={maxLength} onChange={e => setMaxLength(e.target.value)} className={inputClass} />
        </div>

        <label className="flex items-center gap-2 mt-4 cursor-pointer text-sm font-medium text-gray-700">
          <input 
            type="checkbox" 
            checked={hasStructure} 
            onChange={e => setHasStructure(e.target.checked)} 
            className="w-4 h-4 rounded-none cursor-pointer"
          />
          Has 3D Structure
        </label>

        <label className="flex items-center gap-2 mt-2 cursor-pointer text-sm font-medium text-gray-700">
          <input 
            type="checkbox" 
            checked={reviewedOnly} 
            onChange={e => setReviewedOnly(e.target.checked)} 
            className="w-4 h-4 rounded-none cursor-pointer"
          />
          Swiss-Prot (Reviewed) Only
        </label>
      </div>

      <div className="pt-6 flex flex-col gap-2 mt-auto">
        <button type="submit" className="w-full bg-[var(--color-primary)] text-white font-bold py-2 px-4 hover:bg-blue-800 transition-colors rounded-none border border-transparent">
          Search Database
        </button>
        <button type="button" onClick={handleClear} className="w-full bg-gray-200 text-gray-800 font-bold py-2 px-4 hover:bg-gray-300 transition-colors rounded-none border border-gray-300">
          Clear Filters
        </button>
      </div>
    </form>
  );
}
