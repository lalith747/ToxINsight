import { Link } from 'react-router-dom';
import {
  Search,
  Library,
  User,
  Wrench,
  GitCompare,
  Dna,
  Activity,
  Download,
  ArrowRight,
  BookOpen,
  Globe,
  Bookmark,
} from 'lucide-react';

// ─── Section component ────────────────────────────────────────────────────────
interface GuideSectionProps {
  number: number;
  icon: React.ReactNode;
  title: string;
  href: string;
  whatItDoes: string;
  howToUse: string[];
}

function GuideSection({ number, icon, title, href, whatItDoes, howToUse }: GuideSectionProps) {
  return (
    <div className="bg-white border border-gray-200">
      {/* Section header */}
      <div className="flex items-center gap-3 px-5 py-3.5 border-b border-gray-200 bg-gray-50">
        <span className="w-7 h-7 bg-[var(--color-primary)] text-white text-xs font-extrabold flex items-center justify-center shrink-0">
          {number}
        </span>
        <span className="text-[var(--color-primary)] flex items-center">{icon}</span>
        <span className="font-bold text-gray-900 text-sm tracking-wide uppercase">{title}</span>
      </div>

      {/* Body */}
      <div className="px-5 py-5 flex flex-col gap-5">
        {/* What it does */}
        <div>
          <div className="text-xs font-bold text-gray-400 uppercase tracking-widest mb-1.5">
            What it does
          </div>
          <p className="text-sm text-gray-700 leading-relaxed">{whatItDoes}</p>
        </div>

        <div className="border-t border-gray-100" />

        {/* How to use */}
        <div>
          <div className="text-xs font-bold text-gray-400 uppercase tracking-widest mb-2.5">
            How to use it
          </div>
          <div className="flex flex-col gap-2">
            {howToUse.map((step, i) => (
              <div
                key={i}
                className="flex items-start gap-3 border border-gray-200 bg-gray-50 px-4 py-3"
              >
                <span className="mt-0.5 w-6 h-6 bg-[var(--color-primary)] text-white text-xs font-extrabold flex items-center justify-center shrink-0">
                  {i + 1}
                </span>
                <span className="text-sm text-gray-700 leading-relaxed">{step}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Try it */}
        <div className="pt-1">
          <Link
            to={href}
            className="inline-flex items-center gap-1.5 text-xs font-bold text-[var(--color-primary)] border border-[var(--color-primary)] px-3 py-1.5 hover:bg-[var(--color-primary)] hover:text-white transition-colors"
          >
            Try it <ArrowRight className="w-3 h-3" />
          </Link>
        </div>
      </div>
    </div>
  );
}

// ─── Page ─────────────────────────────────────────────────────────────────────
export default function Guide() {
  return (
    <div className="flex flex-col gap-6 max-w-3xl mx-auto py-6">

      {/* Header */}
      <div className="flex flex-col gap-3">
        <div className="flex items-center gap-2 text-xs font-bold text-gray-400 uppercase tracking-widest">
          <BookOpen className="w-4 h-4" />
          User Guide
        </div>
        <h1 className="text-3xl font-extrabold text-gray-900 tracking-tight">
          How to Use ToxINsight
        </h1>
        <p className="text-base text-gray-600 leading-relaxed max-w-2xl">
          A step-by-step guide to exploring venom toxin data — from basic keyword search to
          structural analysis, sequence alignment, and bulk export.
        </p>
        <div className="h-0.5 bg-[var(--color-primary)] w-16" />
      </div>

      {/* ── Sections ── */}
      <GuideSection
        number={1}
        icon={<Search className="w-4 h-4" />}
        title="Search"
        href="/search"
        whatItDoes="Fuzzy, typo-tolerant search across protein names, UniProt IDs, species, and families. Filter by protein family, taxonomic family, species, molecular mass range, and structure or review status."
        howToUse={[
          'Type a keyword (e.g. "phospholipase", "Naja", "P60274") into the search box.',
          'Optionally narrow results using the sidebar filters — family, species, mass range, or status.',
          'Click Search Database to run the query.',
          'Click any protein name in the results table to open its full profile.',
        ]}
      />

      <GuideSection
        number={2}
        icon={<Library className="w-4 h-4" />}
        title="Taxonomy Browse"
        href="/taxonomy"
        whatItDoes="Browse the database by evolutionary classification — snake families (e.g. Elapidae, Viperidae) down to genera (e.g. Naja, Crotalus) and individual species. Useful when you know the organism but not the protein name."
        howToUse={[
          'Click a top-level family (e.g. Viperidae) to expand it.',
          'Select a genus to see all species under it.',
          'Click a species to view every protein entry sourced from that organism.',
        ]}
      />

      <GuideSection
        number={3}
        icon={<User className="w-4 h-4" />}
        title="Protein Detail Page"
        href="/search"
        whatItDoes="A complete profile for a single toxin entry — amino acid sequence, physicochemical properties, GO terms, literature references, 3D AlphaFold and Experimental structure viewers, binding pockets, structural motifs, interactions, and known ligands. You can also generate a downloadable PDF report."
        howToUse={[
          'Reach this page by clicking any protein name in Search, Taxonomy, or BLAST results.',
          'Scroll through the tabbed sections: Overview, Sequence, Structure, GO Terms, References.',
          'Click the "Download PDF Report" button in the quick links panel to generate a printable summary.',
          'Use the "Structure and Structural Features" button at the bottom to jump to the full analysis panel.',
        ]}
      />

      <GuideSection
        number={4}
        icon={<Wrench className="w-4 h-4" />}
        title="BLAST / Sequence Query"
        href="/query/sequence"
        whatItDoes="Paste a raw amino acid sequence to find matching or similar toxins. Distinguishes between an exact match already in the database, a hit in UniProt not yet ingested, or a novel sequence — and ranks all near-matches by identity percentage."
        howToUse={[
          'Navigate to the BLAST page.',
          'Paste your query amino acid sequence (single-letter code, no headers needed).',
          'Click Search and wait for results.',
          'Review the ranked hits — identity %, E-value, and a direct link to each matching protein.',
        ]}
      />

      <GuideSection
        number={5}
        icon={<GitCompare className="w-4 h-4" />}
        title="Pairwise Toxin Comparison"
        href="/compare"
        whatItDoes="Side-by-side comparison of exactly two proteins — a radar chart of physicochemical properties, a pairwise sequence alignment, and a 3D structural superimposition tool to calculate RMSD and TM-score."
        howToUse={[
          'Go to the Search page and run any query.',
          'Tick the checkbox next to exactly two proteins in the results table.',
          'Click "Pairwise Toxin Comparison (2)" in the floating panel at the bottom-right.',
          'The Pairwise Toxin Comparison page loads automatically with both proteins pre-loaded.',
          'Toggle "Superimposed Overlay" to align both structures in 3D using US-align and download the merged PDB.',
        ]}
      />

      <GuideSection
        number={6}
        icon={<Dna className="w-4 h-4" />}
        title="MSA — Multiple Sequence Alignment"
        href="/msa"
        whatItDoes="Aligns 2 or more selected protein sequences using EBI Clustal Omega. Useful for spotting conserved residues, divergent regions, and evolutionary relationships across a toxin family or genus."
        howToUse={[
          'Go to the Search page and run a query.',
          'Tick checkboxes next to 2 or more proteins.',
          'Click "Align Selected (N)" in the floating panel at the bottom-right.',
          'The MSA page submits sequences to EBI, polls for completion, and displays the Clustal alignment.',
        ]}
      />

      <GuideSection
        number={7}
        icon={<Activity className="w-4 h-4" />}
        title="Structure and Structural Features"
        href="/analysis"
        whatItDoes="A database-wide dashboard showing which proteins have completed computational analyses — 3D binding pockets (DoGSiteScorer), structural motifs, STRING interaction networks, and known ligands. A quick audit of structural coverage across the entire database."
        howToUse={[
          'Navigate to Structure & Features from the sidebar.',
          'Browse the table — each column shows whether that analysis is complete (✓), pending, or unavailable.',
          'Click any protein row to jump to its Protein Detail page and trigger or view individual analyses.',
        ]}
      />

      <GuideSection
        number={8}
        icon={<Download className="w-4 h-4" />}
        title="Bulk Export"
        href="/search"
        whatItDoes="Download your current search results as a FASTA file (sequences only) or a CSV file (full metadata table) for offline analysis, database ingestion, or inclusion in publications."
        howToUse={[
          'Go to the Search page and apply any combination of filters.',
          'In the sidebar, click "Export FASTA" to download all matching sequences in FASTA format.',
          'Or click "Export CSV" to download the full metadata table (UniProt ID, name, species, mass, family, etc.).',
          'The export reflects whatever filters are currently active — no separate step needed.',
        ]}
      />

      <GuideSection
        number={9}
        icon={<Globe className="w-4 h-4" />}
        title="Distribution Atlas"
        href="/atlas"
        whatItDoes="Interactive global map showing the geographical distribution and species richness of 237 venomous snake species across 124 territories."
        howToUse={[
          'Click the Atlas link in the navigation bar.',
          'Hover over any country to see its species count and top venomous families.',
          'Use the toggle modes in the sidebar to view richness by species, family dominance, or specific countries.',
        ]}
      />

      <GuideSection
        number={10}
        icon={<Bookmark className="w-4 h-4" />}
        title="My Workspace & Collections"
        href="/workspace"
        whatItDoes="Save and curate your own list of proteins of interest directly in your browser. Organize selected targets to analyze later, export to CSV/FASTA, or run multiple sequence alignments."
        howToUse={[
          'Click the bookmark icon on any protein card or table row to save it to your workspace.',
          'Access "My Workspace" from the navigation bar.',
          'View all saved proteins, export their data in bulk, or clear the list when finished.',
        ]}
      />

      {/* Footer tip */}
      <div className="border-t border-gray-200 pt-5 text-xs text-gray-400 leading-relaxed">
        <strong className="text-gray-500">Tip:</strong> Every protein name across the platform is a
        clickable link — it always opens that protein's full detail page. The floating selection
        panel on the Search page tracks your checked proteins and shows which actions are available
        based on how many you have selected (Pairwise Toxin Comparison requires exactly 2; MSA requires 2 or more).
      </div>

    </div>
  );
}
