import { useState, useCallback } from 'react';
import { useParams, Link } from 'react-router-dom';
import { useProtein } from '../api/queries/useProtein';
import { StructureViewer } from '../components/ui/StructureViewer';
import AlphaFoldPanel from '../components/protein/AlphaFoldPanel';
import ESMFoldPredictor from '../components/protein/ESMFoldPredictor';
import StructureMetadata from '../components/protein/StructureMetadata';

import { useWorkspace } from '../context/WorkspaceContext';
import { Bookmark, BookmarkCheck, FileText } from 'lucide-react';
import { generateProteinReport } from '../utils/generateReport';
import Legend, { type LegendItem } from '../components/ui/Legend';

const PROTEIN_DETAIL_LEGEND_ITEMS: LegendItem[] = [
  // Symbols
  { type: 'symbol', label: 'SWISS-PROT', description: 'Manually curated UniProt entry — highest reliability, reviewed by UniProt experts.' },
  { type: 'symbol', label: 'TREMBL', description: 'Computationally annotated UniProt entry — not manually reviewed; treat with more caution.' },
  { type: 'symbol', label: 'EXPERIMENTAL', description: 'Structure determined by experiment (X-ray, cryo-EM, NMR) and deposited in the PDB. Highest structural confidence.' },
  { type: 'symbol', label: 'ALPHAFOLD', description: 'Structure predicted by AlphaFold 2. High accuracy for well-conserved regions; lower confidence (pLDDT < 70) in disordered regions.' },
  { type: 'symbol', label: 'ESMFOLD', description: 'Structure predicted on-demand by ESMFold. Fast, single-sequence prediction — useful when no AlphaFold model exists.' },
  // Physicochemical terms
  { type: 'term', label: 'Mass (MW)', description: 'Molecular weight of the protein in Daltons (Da). Calculated from the amino acid sequence.' },
  { type: 'term', label: 'pI', description: 'Isoelectric Point — the pH at which the protein carries no net electrical charge. Relevant for gel electrophoresis and solubility.' },
  { type: 'term', label: 'GRAVY', description: 'Grand Average of Hydropathy — a measure of overall hydrophobicity. Positive values indicate a more hydrophobic (membrane-associated) protein; negative values indicate a more hydrophilic protein.' },
  { type: 'term', label: 'Instability Index', description: 'A predicted measure of protein stability in solution. Values above 40 suggest the protein may be unstable in a test tube.' },
  { type: 'term', label: 'Aliphatic Index', description: 'Relative volume occupied by aliphatic side chains (Ala, Val, Ile, Leu). Higher values are associated with increased thermostability.' },
  // GO / reference terms
  { type: 'term', label: 'GO Term', description: 'Gene Ontology term — a standardised annotation describing a protein’s Molecular Function, Biological Process, or Cellular Component.' },
  { type: 'term', label: 'DOI / PMID', description: 'Standard identifiers linking to the original published research. DOI is a persistent web link; PMID is a PubMed identifier.' },
];

type StructureTab = 'viewer' | 'esmfold';

const GO_CATEGORY_COLORS: Record<string, string> = {
  'Biological Process': 'bg-blue-100 text-blue-800',
  'Molecular Function': 'bg-green-100 text-green-800',
  'Cellular Component': 'bg-purple-100 text-purple-800',
};

function SequenceDisplay({ sequence }: { sequence: string }) {
  const [copied, setCopied] = useState(false);

  const copy = useCallback(() => {
    navigator.clipboard.writeText(sequence).then(() => {
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    });
  }, [sequence]);

  // Color-code by chemistry
  const colorFor = (aa: string) => {
    if ('AVILMFWP'.includes(aa)) return 'text-violet-700';
    if ('GSTCYNQ'.includes(aa)) return 'text-sky-600';
    if ('KRH'.includes(aa)) return 'text-green-700';
    if ('DE'.includes(aa)) return 'text-red-600';
    return 'text-gray-700';
  };

  return (
    <div>
      <div className="flex justify-between items-center mb-2">
        <div className="text-xs text-gray-500 flex gap-3">
          <span className="text-violet-700 font-semibold">■ Hydrophobic</span>
          <span className="text-sky-600 font-semibold">■ Polar</span>
          <span className="text-green-700 font-semibold">■ (+) Charged</span>
          <span className="text-red-600 font-semibold">■ (−) Charged</span>
        </div>
        <button onClick={copy} className="btn-secondary text-xs py-1">
          {copied ? '✓ Copied!' : '⎘ Copy FASTA'}
        </button>
      </div>
      <div className="bg-gray-50 border border-gray-200 p-3 font-mono text-xs leading-relaxed max-h-40 overflow-y-auto break-all">
        {sequence.split('').map((aa, i) => (
          <span key={i} className={colorFor(aa)}>{aa}</span>
        ))}
      </div>
      <p className="text-xs text-gray-400 mt-1">{sequence.length} amino acids</p>
    </div>
  );
}

// ── Save to Workspace button ──────────────────────────────────────────────────
function SaveButton({ protein }: { protein: any }) {
  const { saveProtein, removeProtein, isSaved, getCollectionsForProtein } = useWorkspace();
  const saved = isSaved(protein.id);
  const [showMenu, setShowMenu] = useState(false);

  return (
    <div className="relative">
      <button
        onClick={() => {
          if (saved) {
            const cols = getCollectionsForProtein(protein.id);
            cols.forEach(c => removeProtein(protein.id, c.id));
          } else {
            saveProtein({
              id: protein.id,
              uniprot_id: protein.uniprot_id,
              name: protein.name,
              species_scientific_name: protein.species.scientific_name,
              family_name: protein.family?.name ?? null,
              family_code: protein.family?.code ?? null,
              sequence_length: protein.length,
            });
            setShowMenu(true);
            setTimeout(() => setShowMenu(false), 2000);
          }
        }}
        className={`btn-secondary text-xs flex items-center gap-1 transition-colors ${
          saved
            ? 'border-green-400 text-green-300 hover:bg-red-900/20 hover:border-red-400 hover:text-red-300'
            : 'border-white/40 text-white hover:bg-white/10'
        }`}
        title={saved ? 'Remove from Workspace' : 'Save to Workspace'}
      >
        {saved
          ? <><BookmarkCheck className="w-3.5 h-3.5" /> Saved</>
          : <><Bookmark className="w-3.5 h-3.5" /> Save</>}
      </button>
      {showMenu && (
        <div className="absolute right-0 top-full mt-1 bg-white border border-gray-200 shadow-lg px-3 py-2 text-xs text-gray-700 font-medium whitespace-nowrap z-50">
          Saved to Workspace
        </div>
      )}
    </div>
  );
}

export default function ProteinDetail() {
  const { id: uniprot_id } = useParams<{ id: string }>();
  const { data: protein, isPending, isError, error } = useProtein(uniprot_id);
  const [selectedStructureId, setSelectedStructureId] = useState<number | null>(null);
  const [structureTab, setStructureTab] = useState<StructureTab>('viewer');

  if (protein?.structures?.length && selectedStructureId === null) {
    setSelectedStructureId(protein.structures[0].id);
  }

  if (isPending) {
    return (
      <div className="flex items-center justify-center min-h-[50vh]">
        <div className="flex flex-col items-center gap-3 text-gray-500">
          <div className="spinner" style={{ width: 32, height: 32, borderWidth: 3 }} />
          <p className="text-sm font-semibold">Loading protein data...</p>
        </div>
      </div>
    );
  }

  if (isError) return (
    <div className="p-8">
      <div className="bg-red-50 border border-red-300 p-4 text-red-700 font-semibold">
        Error loading protein: {(error as any)?.message}
      </div>
    </div>
  );

  if (!protein) return (
    <div className="p-8 text-gray-600 font-semibold">Protein not found.</div>
  );

  const selectedStructure = protein.structures.find(s => s.id === selectedStructureId);
  const isAlphaFold = selectedStructure?.source?.toLowerCase().includes('alphafold');
  const format = selectedStructure?.file_path?.toLowerCase().endsWith('.pdb') ? 'pdb' : 'cif';

  const handleFastaDownload = () => {
    const fasta = `>${protein.uniprot_id} ${protein.name} OS=${protein.species.scientific_name}\n${protein.sequence.match(/.{1,80}/g)?.join('\n')}`;
    const blob = new Blob([fasta], { type: 'text/plain' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = `${protein.uniprot_id}.fasta`;
    document.body.appendChild(a); a.click();
    document.body.removeChild(a); URL.revokeObjectURL(url);
  };

  const handleStructureDownload = () => {
    if (!selectedStructureId) return;
    const baseUrl = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';
    window.open(`${baseUrl}/structures/${selectedStructureId}/download`, '_blank');
  };

  const props = protein.properties;

  return (
    <div className="flex flex-col gap-6">

      {/* ── HERO HEADER ──────────────────────────────────────────────── */}
      <div className="bg-[var(--color-primary)] text-white px-6 py-5" style={{ boxShadow: '0 2px 8px rgba(0,0,0,0.15)' }}>
        <div className="flex flex-col lg:flex-row lg:items-start lg:justify-between gap-4">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-3 mb-2">
              <span className="font-mono text-sm text-blue-200 bg-white/10 px-2 py-0.5 tracking-wider">
                {protein.uniprot_id}
              </span>
              <a
                href={`https://www.uniprot.org/uniprotkb/${protein.uniprot_id}`}
                target="_blank" rel="noreferrer"
                className="text-xs text-blue-200 hover:text-white flex items-center gap-1"
              >
                UniProt ↗
              </a>
            </div>
            <h1 className="text-2xl font-bold tracking-tight leading-tight mb-3 break-words">{protein.name}</h1>
            <div className="flex flex-wrap gap-2">
              {protein.reviewed ? (
                <span className="badge-score bg-green-500 text-white font-bold tracking-wide">Swiss-Prot</span>
              ) : (
                <span className="badge-score bg-yellow-500 text-white font-bold tracking-wide">TrEMBL (Unreviewed)</span>
              )}
              <span className="badge-score bg-white/20 text-white">{protein.family.name}</span>
              <span className="badge-score bg-white/20 text-white italic">{protein.species.scientific_name}</span>
              <span className="badge-score bg-white/20 text-white">{protein.length} AA</span>
              {protein.structures.length > 0 && (
                <span className="badge-score bg-green-500 text-white">
                  {protein.structures.length} Structure{protein.structures.length !== 1 ? 's' : ''}
                </span>
              )}
            </div>
          </div>

          {/* Quick download actions */}
          <div className="flex gap-2 flex-shrink-0 flex-wrap">
            <button onClick={handleFastaDownload} className="btn-secondary text-xs border-white/40 text-white hover:bg-white/10">
              ↓ FASTA
            </button>
            {selectedStructureId && (
              <button onClick={handleStructureDownload} className="btn-secondary text-xs border-white/40 text-white hover:bg-white/10">
                ↓ Structure
              </button>
            )}
            <button
              onClick={() => generateProteinReport(protein)}
              className="btn-secondary text-xs border-white/40 text-white hover:bg-white/10 flex items-center gap-1"
              title="Generate PDF Report"
            >
              <FileText className="w-3.5 h-3.5" /> Report
            </button>
            <SaveButton protein={protein} />
          </div>
        </div>
      </div>

      {/* ── MAIN GRID ────────────────────────────────────────────────── */}
      <div className="flex flex-col lg:flex-row gap-6">

        {/* LEFT COLUMN */}
        <div className="flex-1 min-w-0 flex flex-col gap-5">

          {/* Function */}
          {protein.function && (
            <div className="card">
              <div className="card-header">Function</div>
              <div className="card-body">
                {(() => {
                  // Split on sentence boundaries (period followed by space or end)
                  const sentences = protein.function
                    .split(/(?<=\.)\s+/)
                    .map(s => s.trim())
                    .filter(s => s.length > 0);
                  return sentences.length > 1 ? (
                    <ul className="space-y-2">
                      {sentences.map((s, i) => (
                        <li key={i} className="flex gap-2 text-sm text-gray-700 leading-relaxed">
                          <span className="text-[var(--color-primary)] font-bold mt-0.5 flex-shrink-0">›</span>
                          <span>{s}</span>
                        </li>
                      ))}
                    </ul>
                  ) : (
                    <p className="text-sm text-gray-700 leading-relaxed">{protein.function}</p>
                  );
                })()}
              </div>
            </div>
          )}

          {/* Physicochemical Properties */}
          {props && (
            <div className="card">
              <div className="card-header">Physicochemical Properties</div>
              <div className="card-body">
                <div className="grid grid-cols-2 gap-x-6 gap-y-3">
                  {[
                    { label: 'Molecular Weight', value: props.molecular_weight ? `${props.molecular_weight.toFixed(1)} Da` : null },
                    { label: 'Isoelectric Point (pI)', value: props.isoelectric_point?.toFixed(2) },
                    { label: 'GRAVY Index', value: props.gravy?.toFixed(3) },
                    { label: 'Instability Index', value: props.instability_index ? `${props.instability_index.toFixed(1)} ${props.instability_index > 40 ? '(Unstable)' : '(Stable)'}` : null },
                    { label: 'Aliphatic Index', value: props.aliphatic_index?.toFixed(1) },
                    { label: 'Charge at pH 7', value: props.charge_at_ph7?.toFixed(2) },
                    { label: 'Aromaticity', value: props.aromaticity?.toFixed(3) },
                    { label: 'Extinction Coeff.', value: props.extinction_coefficient?.toFixed(0) },
                  ].filter(r => r.value != null).map(row => (
                    <div key={row.label} className="border-b border-gray-100 pb-2">
                      <p className="text-xs text-gray-500 mb-0.5">{row.label}</p>
                      <p className="text-sm font-bold font-mono text-gray-800">{row.value}</p>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}

          {/* Sequence */}
          <div className="card">
            <div className="card-header">Amino Acid Sequence</div>
            <div className="card-body">
              <SequenceDisplay sequence={protein.sequence} />
            </div>
          </div>

          {/* GO Terms */}
          {protein.go_terms.length > 0 && (
            <div className="card">
              <div className="card-header">Gene Ontology (GO)</div>
              <div className="card-body">
                <div className="flex flex-col gap-2">
                  {protein.go_terms.map(go => (
                    <div key={go.id} className="flex items-start gap-2">
                      <span className={`badge-score flex-shrink-0 mt-0.5 ${GO_CATEGORY_COLORS[go.category || ''] || 'bg-gray-100 text-gray-700'}`}>
                        {go.go_id}
                      </span>
                      <span className="text-sm text-gray-700">{go.term}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}

          {/* References */}
          {protein.references.length > 0 && (
            <div className="card">
              <div className="card-header">Literature References</div>
              <div className="card-body">
                <div className="flex flex-col gap-4">
                  {protein.references.slice(0, 5).map(ref => (
                    <div key={ref.id} className="border-l-2 border-[var(--color-primary)] pl-3">
                      {ref.title && <p className="text-sm font-semibold text-gray-800 mb-0.5">{ref.title}</p>}
                      {ref.authors && <p className="text-xs text-gray-600 mb-0.5">{ref.authors}</p>}
                      <div className="flex items-center gap-2 flex-wrap">
                        {ref.journal && <span className="text-xs text-gray-500 italic">{ref.journal}</span>}
                        {ref.year && <span className="text-xs text-gray-500">({ref.year})</span>}
                        {ref.pubmed_id && (
                          <a href={`https://pubmed.ncbi.nlm.nih.gov/${ref.pubmed_id}`} target="_blank" rel="noreferrer"
                            className="badge-score bg-blue-100 text-blue-800 hover:bg-blue-200">
                            PMID: {ref.pubmed_id}
                          </a>
                        )}
                        {ref.doi && (
                          <a href={`https://doi.org/${ref.doi}`} target="_blank" rel="noreferrer"
                            className="badge-score bg-gray-100 text-gray-700 hover:bg-gray-200">
                            DOI ↗
                          </a>
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          )}
        </div>

        {/* RIGHT COLUMN */}
        <div className="flex-1 min-w-0 flex flex-col gap-5">

          {/* 3D Viewer */}
          <div className="card">
            <div className="card-header flex items-center justify-between">
              <span>3D Structure Viewer</span>
              {protein.structures.length > 0 && (
                <div className="flex gap-1">
                  <button
                    className={`tab-btn text-xs py-1 ${structureTab === 'viewer' ? 'active text-white border-white' : 'text-blue-200'}`}
                    onClick={() => setStructureTab('viewer')}
                  >
                    Loaded Structures
                  </button>
                  <button
                    className={`tab-btn text-xs py-1 ${structureTab === 'esmfold' ? 'active text-white border-white' : 'text-blue-200'}`}
                    onClick={() => setStructureTab('esmfold')}
                  >
                    ⚡ ESMFold
                  </button>
                </div>
              )}
            </div>
            <div className="card-body">
              {structureTab === 'esmfold' ? (
                <ESMFoldPredictor sequence={protein.sequence} uniprotId={protein.uniprot_id} />
              ) : protein.structures.length > 0 ? (
                <div className="flex flex-col gap-3">
                  {/* Structure selector */}
                  {protein.structures.length > 1 && (
                    <select
                      className="border border-gray-300 p-2 text-sm bg-white w-full"
                      value={selectedStructureId || ''}
                      onChange={e => setSelectedStructureId(Number(e.target.value))}
                    >
                      {protein.structures.map(s => (
                        <option key={s.id} value={s.id}>
                          {s.source.toUpperCase()} {s.pdb_id ? `(${s.pdb_id})` : ''} — {s.method || 'Predicted'}
                          {s.resolution ? ` · ${s.resolution}Å` : ''}
                        </option>
                      ))}
                    </select>
                  )}

                  {/* Viewer */}
                  {selectedStructureId && (
                    <StructureViewer structureId={selectedStructureId} format={format} />
                  )}

                  {/* AlphaFold confidence */}
                  {selectedStructure && isAlphaFold && (
                    <AlphaFoldPanel structure={selectedStructure} />
                  )}

                  {/* RCSB metadata (for PDB structures) */}
                  {selectedStructure?.pdb_id && (
                    <StructureMetadata pdbId={selectedStructure.pdb_id} />
                  )}
                </div>
              ) : (
                <div>
                  <div className="empty-state mb-4">
                    <svg className="w-10 h-10 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                      <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5}
                        d="M19.428 15.428a2 2 0 00-1.022-.547l-2.387-.477a6 6 0 00-3.86.517l-.318.158a6 6 0 01-3.86.517L6.05 15.21a2 2 0 00-1.806.547M8 4h8l-1 1v5.172a2 2 0 00.586 1.414l5 5c1.26 1.26.367 3.414-1.415 3.414H4.828c-1.782 0-2.674-2.154-1.414-3.414l5-5A2 2 0 009 10.172V5L8 4z" />
                    </svg>
                    <p className="text-sm font-semibold">No 3D structures in database</p>
                    <p className="text-xs">Use ESMFold to predict one from the sequence.</p>
                  </div>
                  <button
                    onClick={() => setStructureTab('esmfold')}
                    className="btn-primary w-full justify-center"
                  >
                    ⚡ Predict with ESMFold
                  </button>
                </div>
              )}
            </div>
          </div>

        </div>
      </div>

      {/* ── ANALYSIS CTA SECTION (Full Width) ────────────────────────────── */}
      <div className="card bg-slate-50 border-slate-200">
        <div className="card-body flex flex-col md:flex-row items-center justify-between gap-4 py-8 px-6">
          <div>
            <h2 className="text-lg font-bold text-slate-800 mb-1">Structural Features</h2>
            <p className="text-sm text-slate-600">
              Learn more about the structure with calculated binding pocket/s details, predictions for structural similarity and interactions along with known ligands reported if any.
            </p>
          </div>
          <Link to={`/proteins/${protein.uniprot_id}/analysis`} className="btn-primary whitespace-nowrap px-6 py-3 shadow-md hover:shadow-lg transition-shadow">
            Open Structural Features &rarr;
          </Link>
        </div>
      </div>

      <Legend items={PROTEIN_DETAIL_LEGEND_ITEMS} />
    </div>
  );
}
