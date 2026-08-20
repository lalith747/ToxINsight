import { useState } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import { Search, ArrowRight, FlaskConical, Dna, Activity, Database, Globe, Box, Library } from 'lucide-react';
import { useStats } from '../api/queries/useStats';
import SearchAutocomplete from '../components/search/SearchAutocomplete';
import toxinsightLogo from '../assets/toxinsight_logo.png';
import FeatureMarquee from '../components/ui/FeatureMarquee';

// ─── Stat Card ───────────────────────────────────────────────────────────────
function StatCard({
  value,
  label,
  isPending,
}: {
  value: string;
  label: string;
  isPending: boolean;
}) {
  return (
    <div className="bg-white border border-gray-200 p-6 flex flex-col justify-center items-center hover:border-[var(--color-primary)] transition-colors">
      {isPending ? (
        <div className="h-10 w-24 bg-gray-100 animate-pulse mb-2" />
      ) : (
        <div className="text-4xl font-extrabold text-gray-900 tabular-nums">{value}</div>
      )}
      <div className="text-xs font-bold text-gray-500 tracking-widest uppercase mt-2">{label}</div>
    </div>
  );
}

// ─── Section Heading ─────────────────────────────────────────────────────────
function SectionHeading({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex items-center gap-3 mb-4">
      <div className="w-1 h-6 bg-[var(--color-primary)]" />
      <h2 className="text-lg font-bold text-gray-900 uppercase tracking-wider">{children}</h2>
    </div>
  );
}

// ─── Capability Card ─────────────────────────────────────────────────────────
function CapabilityCard({
  icon,
  title,
  description,
  href,
}: {
  icon: React.ReactNode;
  title: string;
  description: string;
  href: string;
}) {
  return (
    <Link
      to={href}
      className="bg-white border border-gray-200 p-5 flex flex-col gap-3 hover:border-[var(--color-primary)] hover:shadow-sm transition-all group"
    >
      <div className="flex items-center gap-3">
        <div className="w-8 h-8 bg-[var(--color-primary)] text-white flex items-center justify-center shrink-0">
          {icon}
        </div>
        <span className="font-bold text-gray-900 text-sm group-hover:text-[var(--color-primary)] transition-colors">
          {title}
        </span>
      </div>
      <p className="text-xs text-gray-600 leading-relaxed">{description}</p>
      <span className="text-xs font-bold text-[var(--color-primary)] flex items-center gap-1 mt-auto">
        Explore <ArrowRight className="w-3 h-3" />
      </span>
    </Link>
  );
}

// ─── Main Page ───────────────────────────────────────────────────────────────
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
    <div className="flex flex-col w-full max-w-5xl mx-auto py-8 px-4 gap-12 relative">
      
      {/* ── Hero ─────────────────────────────────────────────────────────── */}
      <section className="flex flex-col items-center text-center gap-3 mt-6">
        <div className="inline-flex items-center gap-2 border border-[var(--color-primary)] border-opacity-30 bg-white px-3 py-1 shadow-sm">
          <span className="w-1.5 h-1.5 rounded-full bg-[var(--color-primary)] animate-pulse" />
          <span className="text-xs font-bold text-[var(--color-primary)] tracking-widest uppercase">
            Snake Venom Toxin Database
          </span>
        </div>

        <h1 className="sr-only">ToxINsight</h1>
        <div className="-mx-4 w-[calc(100%+2rem)] sm:-mx-8 sm:w-[calc(100%+4rem)] flex justify-center pointer-events-none relative">
          <img
            src={toxinsightLogo}
            alt="ToxINsight — Snake Venom Toxin Database"
            className="w-full object-contain"
            style={{
              mixBlendMode: 'multiply',
              maxHeight: '500px',
              transform: 'scale(1.65)',
              marginTop: '-3rem',
              marginBottom: '-8rem'
            }}
          />
        </div>

        <p className="max-w-2xl text-gray-700 leading-relaxed text-base mt-1">
          A comprehensive, research-oriented platform for the molecular exploration of venom biology.
          Sequence repositories, experimental and AlphaFold 3D structures, interaction networks, geographical distributions, and multi-layered analytical
          tools — all in one place.
        </p>

        <form onSubmit={handleSearchSubmit} className="w-full max-w-2xl mt-4 relative">
          <div className="absolute inset-y-0 left-0 pl-4 flex items-center pointer-events-none z-10">
            <Search className="h-5 w-5 text-gray-400" />
          </div>
          <SearchAutocomplete
            value={searchQuery}
            onChange={setSearchQuery}
            placeholder="Search by UniProt ID, protein name, species, or family…"
            className="block w-full pl-12 pr-32 py-4 border-2 border-gray-200 bg-white text-base focus:border-[var(--color-primary)] outline-none transition-colors"
          />
          <button
            type="submit"
            className="absolute inset-y-0 right-0 bg-[var(--color-primary)] text-white px-6 font-bold text-sm hover:bg-[var(--color-primary-dark)] transition-colors"
          >
            Search
          </button>
        </form>

        <div className="flex items-center gap-4 text-xs text-gray-500 mt-1">
          <span>Quick access:</span>
          <Link to="/taxonomy" className="hover:text-[var(--color-primary)] hover:underline font-medium">Browse Taxonomy</Link>
          <span>·</span>
          <Link to="/query/sequence" className="hover:text-[var(--color-primary)] hover:underline font-medium">BLAST Search</Link>
          <span>·</span>
          <Link to="/msa" className="hover:text-[var(--color-primary)] hover:underline font-medium">MSA</Link>
          <span>·</span>
          <Link to="/analysis" className="hover:text-[var(--color-primary)] hover:underline font-medium">Structure & Structural Features</Link>
        </div>
      </section>

      {/* ── Live Stats Strip ─────────────────────────────────────────────── */}
      <section className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <StatCard
          value={stats?.total_proteins.toLocaleString() ?? '—'}
          label="Toxin Entries"
          isPending={isPending}
        />
        <StatCard
          value={stats?.total_species.toLocaleString() ?? '—'}
          label="Species Covered"
          isPending={isPending}
        />
        <StatCard
          value={stats?.total_structures.toLocaleString() ?? '—'}
          label="3D Structures"
          isPending={isPending}
        />
      </section>

      {/* ── Feature Marquee ──────────────────────────────────────────────── */}
      <div className="-mx-4">
        <FeatureMarquee />
      </div>

      {/* ── About ────────────────────────────────────────────────────────── */}
      <section className="bg-white border border-gray-200 p-8">
        <SectionHeading>About ToxINsight</SectionHeading>
        <p className="text-gray-700 leading-7 text-base">
          The Snake Venom Toxin Database is a comprehensive, research-oriented platform designed to
          advance the molecular understanding of venom biology and its translational potential. It
          consolidates complete sequence repositories with structural information. Beyond
          sequence–structure integration, the database provides multi-layered analytical tools that
          enable comparative exploration of toxin diversity, function, and mechanism. By combining
          bioinformatics rigor, structural modeling, and interaction mapping, the database provides
          a critical platform for drug discovery and mechanistic insight.
        </p>
      </section>

      {/* ── Platform Capabilities ────────────────────────────────────────── */}
      <section>
        <SectionHeading>Platform Capabilities</SectionHeading>
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
          <CapabilityCard
            icon={<Activity className="w-4 h-4" />}
            title="Structure and Structural Features"
            description="Comprehensive overview of all toxin entries, highlighting structural data, binding pockets, motifs, interactions, and ligands. A quick reference for assessing structural information across the database."
            href="/analysis"
          />
          <CapabilityCard
            icon={<Dna className="w-4 h-4" />}
            title="Multiple Sequence Alignment"
            description="Select any set of toxin sequences and align them via EBI Clustal Omega. View conservation patterns, identify conserved residues, and compare divergent lineages."
            href="/msa"
          />
          <CapabilityCard
            icon={<FlaskConical className="w-4 h-4" />}
            title="BLAST Sequence Search"
            description="Submit a query amino acid sequence and retrieve homologous toxin entries ranked by similarity score. Powered by local BLAST alignment."
            href="/query/sequence"
          />
          <CapabilityCard
            icon={<Database className="w-4 h-4" />}
            title="Protein Search"
            description="Filter the full toxin database by species, protein family, molecular weight, sequence review status, and free-text keyword with fuzzy matching."
            href="/search"
          />
          <CapabilityCard
            icon={<Library className="w-4 h-4" />}
            title="Taxonomy Browser"
            description="Navigate the full taxonomic tree of 237 venomous species across Viperidae, Elapidae, Colubridae and more. Drill down to species-level protein inventories."
            href="/taxonomy"
          />
          <CapabilityCard
            icon={<Box className="w-4 h-4" />}
            title="Structure Comparison"
            description="Select two proteins and view their 3D structures side-by-side, run pairwise sequence alignment, and compare physicochemical property radar charts."
            href="/compare"
          />
          <CapabilityCard
            icon={<Globe className="w-4 h-4" />}
            title="Distribution Atlas"
            description="Explore an interactive global map detailing the geographic distribution of 237 venomous snake species across 124 countries and territories."
            href="/atlas"
          />
        </div>
      </section>

      {/* ── Snake Venom Toxin ────────────────────────────────────────────── */}
      <section>
        <SectionHeading>Snake Venom Toxin</SectionHeading>
        <div className="flex flex-col gap-5">
          <p className="text-gray-700 leading-7 text-base">
            Snake venoms are complex mixtures of biologically active proteins and peptides that
            have evolved for prey immobilization and defence. These toxins act on diverse molecular
            targets, including enzymes, ion channels, and receptors, producing effects that range
            from neurotoxicity and cytotoxicity to disruption of blood coagulation. Their structural
            and functional diversity makes them both dangerous in envenomation and uniquely valuable
            for biomedical research.
          </p>
          <p className="text-gray-700 leading-7 text-base">
            Understanding snake venom toxins becomes significant to gain insight into the
            mechanistic of these toxins and the evolutionary strategies of venomous species. Venom
            components have also inspired drug discovery and therapeutic development, leading to
            anticoagulants, analgesics, and cardiovascular drugs. A systematic exploration of venom
            toxins therefore not only deepens our understanding of their biology and helps us
            strategize for antivenom development but also opens pathways to novel pharmacological
            applications.
          </p>
        </div>
      </section>

      {/* ── Footer strip ─────────────────────────────────────────────────── */}
      <footer className="border-t border-gray-200 pt-6 flex flex-col sm:flex-row items-center justify-between gap-2 text-xs text-gray-400">
        <span>© {new Date().getFullYear()} ToxINsight · Snake Venom Toxin Database</span>
        <div className="flex gap-4">
          <Link to="/about" className="hover:text-gray-600 hover:underline">About</Link>
          <Link to="/submit" className="hover:text-gray-600 hover:underline">Submit Data</Link>
          <Link to="/search" className="hover:text-gray-600 hover:underline">Search</Link>
        </div>
      </footer>

    </div>
  );
}
