import { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { Search } from 'lucide-react';
import { useStats } from '../api/queries/useStats';
import { InfoTile } from '../components/ui/InfoTile';

export default function Home() {
  const [searchQuery, setSearchQuery] = useState('');
  const navigate = useNavigate();
  const { data: stats, isPending } = useStats();

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (searchQuery.trim()) {
      navigate(`/search?q=${encodeURIComponent(searchQuery.trim())}`);
    }
  };

  return (
    <div className="flex flex-col w-full max-w-5xl mx-auto py-8 px-4 gap-12">
      
      {/* 1. Header / Hero Section */}
      <section className="flex flex-col items-center text-center gap-4 mt-8">
        <h1 className="text-5xl font-extrabold text-gray-900 tracking-tight">VenomScope</h1>
        <h2 className="text-xl text-blue-600 font-medium tracking-wide uppercase">A computational venom protein database</h2>
        <p className="max-w-2xl text-gray-600 leading-relaxed text-lg mt-2">
          VenomScope is a comprehensive platform for the exploration, search, and analysis of venom proteins. 
          Browse our extensive taxonomy, perform sequence-based BLAST queries, and dive into 
          computational structural analyses including binding pockets, motifs, interactions, and ligands.
        </p>

        {/* 2. Simple Search Bar */}
        <form onSubmit={handleSearchSubmit} className="w-full max-w-xl mt-6 relative shadow-sm">
          <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none">
            <Search className="h-5 w-5 text-gray-400" />
          </div>
          <input
            type="text"
            className="block w-full pl-11 pr-4 py-4 border border-gray-300 rounded bg-white text-lg focus:ring-[var(--color-primary)] focus:border-[var(--color-primary)] outline-none transition-shadow"
            placeholder="Search by UniProt ID, protein name, or family..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
          <button type="submit" className="hidden">Submit</button>
        </form>
      </section>

      {/* 3. Live Stats Strip */}
      <section className="grid grid-cols-1 md:grid-cols-3 gap-6">
        <div className="bg-white border border-gray-200 shadow-sm rounded p-6 flex flex-col justify-center items-center">
          {isPending ? <div className="spinner mb-2" /> : <div className="text-4xl font-bold text-gray-900">{stats?.total_proteins.toLocaleString() || '—'}</div>}
          <div className="text-sm font-bold text-gray-500 tracking-wider uppercase mt-2">Total Proteins</div>
        </div>
        <div className="bg-white border border-gray-200 shadow-sm rounded p-6 flex flex-col justify-center items-center">
          {isPending ? <div className="spinner mb-2" /> : <div className="text-4xl font-bold text-gray-900">{stats?.total_species.toLocaleString() || '—'}</div>}
          <div className="text-sm font-bold text-gray-500 tracking-wider uppercase mt-2">Species Covered</div>
        </div>
        <div className="bg-white border border-gray-200 shadow-sm rounded p-6 flex flex-col justify-center items-center">
          {isPending ? <div className="spinner mb-2" /> : <div className="text-4xl font-bold text-gray-900">{stats?.total_structures.toLocaleString() || '—'}</div>}
          <div className="text-sm font-bold text-gray-500 tracking-wider uppercase mt-2">3D Structures</div>
        </div>
      </section>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
        
        {/* 4. Educational section: "What is Antivenom?" */}
        <section className="flex flex-col">
          <InfoTile title="What is Antivenom?" headerClassName="bg-blue-50 text-blue-900 font-bold border-b border-gray-200">
            <div className="p-2 space-y-4 text-gray-700 leading-relaxed">
              {/* @Antigravity Flag: Insert static placeholder text here, to be replaced with final copy provided by the user. */}
              <p>
                Antivenoms are the only scientifically validated treatment for snakebite envenoming. They consist of antibodies or antibody fragments purified from the plasma of animals (usually horses or sheep) that have been hyperimmunized with specific snake venoms.
              </p>
              <p>
                Antivenoms are typically classified as either monovalent (raised against the venom of a single species) or polyvalent (raised against the venoms of multiple species). Polyvalent antivenoms offer broader geographic coverage but may have lower specific neutralizing capacity per mg of protein compared to monovalent products.
              </p>
              <p>
                The production process involves venom collection, animal immunization, plasma harvesting, and subsequent purification of immunoglobulins to yield F(ab')2 or Fab fragments, which constitute the final therapeutic product.
              </p>
            </div>
          </InfoTile>
        </section>

        {/* 5. Antivenom / Toxin Families */}
        <section className="flex flex-col">
          <InfoTile title="Antivenom / Toxin Families" headerClassName="bg-purple-50 text-purple-900 font-bold border-b border-gray-200">
            <div className="p-2 space-y-6 text-gray-700 leading-relaxed">
              
              <div>
                <h3 className="font-semibold text-gray-900 text-base mb-2 border-b pb-1">Toxin Families in this Database</h3>
                <p className="text-sm mb-3">
                  These represent the evolutionary and structural classes of individual protein components found within venom. You can browse proteins categorized by these families in VenomScope:
                </p>
                <div className="flex flex-wrap gap-2">
                  <Link to="/search?protein_family=PLA2" className="badge-score bg-gray-100 hover:bg-gray-200 text-gray-800 transition-colors">PLA2</Link>
                  <Link to="/search?protein_family=3FTx" className="badge-score bg-gray-100 hover:bg-gray-200 text-gray-800 transition-colors">3FTx</Link>
                  <Link to="/search?protein_family=SVMP" className="badge-score bg-gray-100 hover:bg-gray-200 text-gray-800 transition-colors">SVMP</Link>
                  <Link to="/taxonomy" className="badge-score bg-blue-100 hover:bg-blue-200 text-blue-800 transition-colors">View All in Taxonomy &rarr;</Link>
                </div>
              </div>

              <div>
                <h3 className="font-semibold text-gray-900 text-base mb-2 border-b pb-1">Antivenom Classification</h3>
                <p className="text-sm">
                  {/* @Antigravity Flag: Static educational text */}
                  Antivenom products are distinct from the individual toxin families they target. They are classified based on the type of antibodies used (e.g., IgG, F(ab')2, Fab) and the spectrum of venoms they neutralize. Understanding the difference between the active toxin proteins (like PLA2s) and the therapeutic antivenom antibodies is crucial for effective snakebite management.
                </p>
              </div>

            </div>
          </InfoTile>
        </section>

        {/* 6. "Where found" section */}
        <section className="flex flex-col lg:col-span-2">
          <InfoTile title="Geographic Distribution (Where found)" headerClassName="bg-emerald-50 text-emerald-900 font-bold border-b border-gray-200">
            <div className="p-2 space-y-4 text-gray-700 leading-relaxed">
              <p>
                Venomous snakes are widely distributed across the globe, predominantly in tropical and subtropical regions. The major medically important venomous snake families are the <strong>Elapidae</strong> and the <strong>Viperidae</strong>.
              </p>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4 mt-4">
                <div className="bg-gray-50 border border-gray-200 rounded p-4">
                  <h4 className="font-bold text-gray-900 mb-1">Elapidae</h4>
                  <p className="text-sm">
                    Includes cobras, mambas, kraits, and coral snakes. They are highly prevalent in <strong>Asia, Africa, and Australia</strong>. Some species (coral snakes) are also found in the Americas. Their venoms are typically rich in neurotoxins such as 3FTxs.
                  </p>
                </div>
                <div className="bg-gray-50 border border-gray-200 rounded p-4">
                  <h4 className="font-bold text-gray-900 mb-1">Viperidae</h4>
                  <p className="text-sm">
                    Includes true vipers (Viperinae) and pit vipers (Crotalinae) like rattlesnakes and lanceheads. They are found <strong>worldwide</strong> (except Australia and Antarctica), with massive medical significance in the Americas, Africa, and Eurasia. Their venoms are typically rich in hemotoxins like SVMPs and SVSPs.
                  </p>
                </div>
              </div>
              <div className="pt-2 text-sm text-right">
                <Link to="/taxonomy" className="text-blue-600 hover:underline font-medium">Explore species data in the Taxonomy browser &rarr;</Link>
              </div>
            </div>
          </InfoTile>
        </section>

      </div>
    </div>
  );
}
