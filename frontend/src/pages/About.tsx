import mahindraLogo from '../assets/mahindra_logo.png';
import erDiagram from '../assets/er_diagram.png';
import toxinsightOverview from '../assets/toxinsight_overview.png';

export default function About() {
  return (
    <div className="flex flex-col gap-10 max-w-5xl mx-auto py-8 px-4 text-slate-800">

      {/* ── Header & Institution Badge ───────────────────────────────────── */}
      <div className="bg-white border border-slate-200 rounded-lg p-6 sm:p-8 shadow-xs flex flex-col gap-6">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-100 pb-6">
          <img 
            src={mahindraLogo} 
            alt="Mahindra University Centre for Life Sciences" 
            className="h-14 sm:h-16 w-auto object-contain self-start" 
          />
          <div className="inline-flex items-center gap-2 px-3 py-1 bg-blue-50 border border-blue-200 text-[var(--color-primary)] rounded-full text-xs font-semibold self-start sm:self-auto">
            <span className="w-2 h-2 rounded-full bg-[var(--color-primary)] animate-pulse" />
            Centre for Life Sciences
          </div>
        </div>

        <div>
          <h1 className="text-3xl font-extrabold text-slate-900 tracking-tight">About ToxINsight</h1>
          <div className="mt-4 flex flex-col gap-3 text-base text-slate-600 leading-relaxed">
            <p>
              <strong>ToxINsight</strong> is an integrated sequence–structure–ligand database specifically engineered for snake venom toxins. Developed at the <strong>Centre for Life Sciences, Mahindra University</strong>, Hyderabad.
            </p>
            <p>
              A comprehensive, research-oriented platform for the molecular exploration of venom biology. Sequence repositories, experimental and AlphaFold 3D structures, interaction networks, geographical distributions, and multi-layered analytical tools — all in one place.
            </p>
            <p>
              ToxINsight features <strong>2,078 curated toxin entries</strong> across <strong>237 snake species</strong> and <strong>11 major venom protein families</strong>.
            </p>
          </div>
        </div>
      </div>

      {/* ── Figure 1: Platform Overview Infographic ───────────────────────── */}
      <section className="bg-white border border-slate-200 rounded-lg p-6 shadow-xs flex flex-col gap-4">
        <div className="flex items-center gap-2 border-b border-slate-100 pb-3">
          <div className="w-1.5 h-5 bg-[var(--color-primary)] rounded-full" />
          <h2 className="text-lg font-bold text-slate-900">Platform Overview & Architecture</h2>
        </div>

        <div className="overflow-hidden rounded border border-slate-200 bg-slate-50 flex justify-center p-2">
          <img
            src={toxinsightOverview}
            alt="ToxINsight Platform Overview — Curated Data, 3D Structures, Analysis Tools, Applications"
            className="w-full max-w-4xl h-auto object-contain rounded shadow-xs"
          />
        </div>

        <div className="text-xs text-slate-600 leading-relaxed bg-slate-50 border border-slate-100 rounded p-4">
          <strong className="text-slate-800">Figure 1 | ToxINsight Platform Overview.</strong> Summary of the integrated ecosystem:
          (1) <em>Curated Data</em> comprising 2,078 toxin entries, 11 families, 237 species spanning 6 snake families, and 2,540 structural models;
          (2) <em>3D Structural Coverage</em> combining 77.6% AlphaFold DB models, 18.5% experimental PDB coordinates, and 4.3% ESMFold gap-filling;
          (3) <em>Analysis Tools</em> including Toxin Atlas, multiple sequence alignment, structural superposition, and ligand binding profiles; and
          (4) <em>Key Applications</em> spanning antivenom design, peptide scaffold drug discovery, machine learning datasets, and comparative venomics.
        </div>
      </section>

      {/* ── Figure 2: Entity-Relationship Schema ──────────────────────────── */}
      <section className="bg-white border border-slate-200 rounded-lg p-6 shadow-xs flex flex-col gap-4">
        <div className="flex items-center gap-2 border-b border-slate-100 pb-3">
          <div className="w-1.5 h-5 bg-[var(--color-primary)] rounded-full" />
          <h2 className="text-lg font-bold text-slate-900">Database Schema (Entity-Relationship Diagram)</h2>
        </div>

        <div className="overflow-hidden rounded border border-slate-200 bg-slate-50 flex justify-center p-2">
          <img
            src={erDiagram}
            alt="ToxINsight Database Schema — Entity Relationship Diagram"
            className="w-full max-w-4xl h-auto object-contain rounded shadow-xs"
          />
        </div>

        <div className="text-xs text-slate-600 leading-relaxed bg-slate-50 border border-slate-100 rounded p-4">
          <strong className="text-slate-800">Figure 2 | Relational Database Architecture.</strong> The schema organizes 11 tables around the primary
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">PROTEIN</code> entity:
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">SPECIES</code> (N:1),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">FAMILY</code> (N:1),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">STRUCTURE</code> (1:N, PDB &amp; AlphaFold),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">PROPERTIES</code> (1:1, MW, pI, GRAVY, instability),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">GO_TERMS</code> (1:N),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">REFERENCES</code> (M:N join),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">PROTEIN_POCKETS</code> (1:1, DoGSiteScorer predictions),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">PROTEIN_MOTIFS</code> (1:1, Foldseek structural alignments),
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">INTERACTIONS</code> (1:N, UniProt IntAct interactome), and
          <code className="text-slate-800 bg-white px-1 py-0.5 rounded border border-slate-200 mx-1">LIGANDS</code> (1:N, BindingDB small-molecule binders).
        </div>
      </section>

    </div>
  );
}
