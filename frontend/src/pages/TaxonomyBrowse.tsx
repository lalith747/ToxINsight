import { useTaxonomyFamilies, useTaxonomyGenera } from '../api/queries/useTaxonomy';
import { InfoTile } from '../components/ui/InfoTile';
import { Link } from 'react-router-dom';
import Legend, { type LegendItem } from '../components/ui/Legend';

const TAXONOMY_LEGEND_ITEMS: LegendItem[] = [
  { type: 'term', label: 'Family (Taxonomic)', description: 'An evolutionary classification grouping related snake species (e.g. Elapidae, Viperidae). Distinct from Protein Family.' },
  { type: 'term', label: 'Genus', description: 'A taxonomic rank one level more specific than Family (e.g. Naja, Crotalus). All species in a genus share a common ancestor.' },
];

export default function TaxonomyBrowse() {
  const { data: families, isPending: familiesPending, isError: familiesIsError, error: familiesError } = useTaxonomyFamilies();
  const { data: genera, isPending: generaPending, isError: generaIsError, error: generaError } = useTaxonomyGenera();

  if (familiesPending || generaPending) {
    return (
      <div className="p-4 border border-gray-300 bg-white text-gray-700 font-medium">
        Loading taxonomy data...
      </div>
    );
  }

  if (familiesIsError || generaIsError) {
    return (
      <div className="p-4 border border-red-500 bg-red-50 text-red-700 font-bold">
        Error loading taxonomy: {(familiesError || generaError)?.message}
      </div>
    );
  }

  return (
    <>
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 items-start">
      {/* Families Column */}
      <InfoTile title="Families">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm text-gray-700">
            <thead className="bg-gray-50 border-b border-gray-200 font-semibold text-gray-600">
              <tr>
                <th className="p-3">Family Name</th>
                <th className="p-3 text-right">Species</th>
                <th className="p-3 text-right">Proteins</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {families?.map((fam) => (
                <tr key={fam.name} className="hover:bg-gray-50 transition-colors">
                  <td className="p-3">
                    <Link to={`/search?taxonomic_family=${fam.name}`} className="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                      {fam.name}
                    </Link>
                  </td>
                  <td className="p-3 text-right">{fam.species_count.toLocaleString()}</td>
                  <td className="p-3 text-right">{fam.protein_count.toLocaleString()}</td>
                </tr>
              ))}
              {families?.length === 0 && (
                <tr>
                  <td colSpan={3} className="p-4 text-center text-gray-500">No families found.</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </InfoTile>

      {/* Genera Column */}
      <InfoTile title="Genera">
        <div className="overflow-x-auto">
          <table className="w-full text-left text-sm text-gray-700">
            <thead className="bg-gray-50 border-b border-gray-200 font-semibold text-gray-600">
              <tr>
                <th className="p-3">Genus Name</th>
                <th className="p-3 text-right">Species</th>
                <th className="p-3 text-right">Proteins</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {genera?.map((gen) => (
                <tr key={gen.name} className="hover:bg-gray-50 transition-colors">
                  <td className="p-3">
                    {/* Genera links navigate to the search page pre-filtered via keyword search */}
                    <Link to={`/search?q=${gen.name}`} className="text-blue-600 hover:text-blue-800 hover:underline font-medium">
                      {gen.name}
                    </Link>
                  </td>
                  <td className="p-3 text-right">{gen.species_count.toLocaleString()}</td>
                  <td className="p-3 text-right">{gen.protein_count.toLocaleString()}</td>
                </tr>
              ))}
              {genera?.length === 0 && (
                <tr>
                  <td colSpan={3} className="p-4 text-center text-gray-500">No genera found.</td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </InfoTile>
    </div>
    <Legend items={TAXONOMY_LEGEND_ITEMS} />
    </>
  );
}
