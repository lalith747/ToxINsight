import React, { useState } from 'react';
import {
  usePockets, useTriggerPockets,
  useMotifs, useTriggerMotifs,
} from '../../api/queries/useAnalysis';
import { useInteractions } from '../../api/queries/useInteractions';
import { useLigands } from '../../api/queries/useLigands';

interface AnalysisPanelProps {
  proteinId: number;
  uniprotId?: string;
  taxonId?: number | string;
}

type Tab = 'pockets' | 'structural' | 'interactions' | 'ligands';

// ─── Shared helpers ──────────────────────────────────────────────────────────

function LoadingState({ message }: { message: string }) {
  return (
    <div className="flex items-center gap-3 bg-blue-50 border border-blue-200 p-4">
      <div className="spinner" />
      <div>
        <p className="text-sm font-bold text-blue-900">{message}</p>
        <p className="text-xs text-blue-700 mt-0.5">This may take 1–3 minutes depending on server load.</p>
      </div>
    </div>
  );
}

function ErrorState({ message }: { message: string }) {
  return (
    <div className="bg-red-50 border border-red-200 p-4">
      <p className="text-sm font-bold text-red-700 mb-1">Analysis Failed</p>
      <p className="text-xs text-red-600">{message}</p>
    </div>
  );
}

function EmptyState({ children }: { children: React.ReactNode }) {
  return (
    <div className="empty-state">
      <svg className="w-10 h-10 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5}
          d="M9.75 9.75l4.5 4.5m0-4.5l-4.5 4.5M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
      </svg>
      {children}
    </div>
  );
}

function ScoreBar({ value, max = 1000, color = 'bg-blue-500' }: { value: number; max?: number; color?: string }) {
  const pct = Math.min((value / max) * 100, 100);
  return (
    <div className="w-full bg-gray-200 h-1.5 mt-1">
      <div className={`h-1.5 ${color}`} style={{ width: `${pct}%` }} />
    </div>
  );
}

// ─── Tab: Binding Pockets ────────────────────────────────────────────────────

function PocketsTab({ proteinId }: { proteinId: number }) {
  const { data, isPending, isError } = usePockets(proteinId);
  const trigger = useTriggerPockets();

  // While the query is in-flight (checking if analysis exists)
  if (isPending) {
    return <LoadingState message="Checking for pocket analysis results..." />;
  }

  // 404 = never triggered yet
  if (!data && isError) {
    return (
      <div>
        <p className="text-sm text-gray-600 mb-4">
          DoGSite3 predicts druggable binding pockets directly from the 3D structure. No results yet for this protein.
        </p>
        <button
          onClick={() => trigger.mutate(proteinId)}
          disabled={trigger.isPending}
          className="btn-primary"
        >
          {trigger.isPending ? <><div className="spinner" /> Triggering...</> : '▶ Analyze Binding Pockets'}
        </button>
      </div>
    );
  }

  if (data?.status === 'pending') {
    return <LoadingState message="DoGSite3 is computing binding pockets from the 3D structure..." />;
  }

  if (data?.status === 'failed') {
    return (
      <div className="bg-red-50 border border-red-200 p-4">
        <p className="text-sm font-bold text-red-700 mb-1">DoGSite3 Analysis Failed</p>
        <p className="text-xs text-red-600 mb-3">The pocket prediction job failed — this usually means the structure file is missing or the external service timed out.</p>
        <button
          onClick={() => trigger.mutate(proteinId)}
          disabled={trigger.isPending}
          className="btn-primary text-xs"
        >
          {trigger.isPending ? <><div className="spinner" /> Retrying...</> : '↺ Retry Analysis'}
        </button>
      </div>
    );
  }

  if (data?.status === 'completed') {
    const pockets = data.pockets;
    if (!Array.isArray(pockets) || pockets.length === 0) {
      return <EmptyState><p className="text-sm">No druggable pockets predicted for this structure.</p></EmptyState>;
    }

    return (
      <div>
        <p className="text-xs text-gray-500 mb-3">
          Showing {pockets.length} predicted pocket{pockets.length !== 1 ? 's' : ''}. Drug Score ≥ 0.5 indicates potential druggability.
        </p>
        <div className="overflow-x-auto">
          <table className="data-table">
            <thead>
              <tr>
                <th>Pocket</th>
                <th>Volume (Å³)</th>
                <th>Surface Area (Å²)</th>
                <th>Drug Score</th>
                <th>Druggability</th>
              </tr>
            </thead>
            <tbody>
              {pockets.map((p: any, i: number) => {
                const score = parseFloat(p.drugScore || p.drug_score || p.DrugScore || 0);
                const isDruggable = score >= 0.5;
                return (
                  <tr key={i}>
                    <td className="font-mono font-bold text-[var(--color-primary)]">{p.name || `Pocket_${i + 1}`}</td>
                    <td>{p.volume || p.Volume || 'N/A'}</td>
                    <td>{p.surface || p.Surface || 'N/A'}</td>
                    <td className="font-bold">{isNaN(score) ? 'N/A' : score.toFixed(3)}</td>
                    <td>
                      <span className={`badge-score ${isDruggable ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-600'}`}>
                        {isDruggable ? 'Druggable' : 'Low'}
                      </span>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    );
  }

  return null;
}

// ─── Tab: Structural Similarity (Foldseek) ───────────────────────────────────

function StructuralTab({ proteinId }: { proteinId: number }) {
  const { data, isPending, isError } = useMotifs(proteinId);
  const trigger = useTriggerMotifs();

  if (isPending) {
    return <LoadingState message="Checking for structural similarity results..." />;
  }

  if (!data && isError) {
    return (
      <div>
        <p className="text-sm text-gray-600 mb-4">
          Foldseek searches the entire PDB and AlphaFold Database for structurally similar proteins using 3D alignment — not just sequence similarity.
        </p>
        <button
          onClick={() => trigger.mutate(proteinId)}
          disabled={trigger.isPending}
          className="btn-primary"
        >
          {trigger.isPending ? <><div className="spinner" /> Triggering...</> : '▶ Search Structural Homologs'}
        </button>
      </div>
    );
  }

  if (data?.status === 'pending') {
    return <LoadingState message="Foldseek is searching PDB100 and AlphaFold50 databases..." />;
  }

  if (data?.status === 'failed') {
    return (
      <div className="bg-red-50 border border-red-200 p-4">
        <p className="text-sm font-bold text-red-700 mb-1">Foldseek Search Failed</p>
        <p className="text-xs text-red-600 mb-3">The structural similarity search failed — this usually means the structure file is missing or Foldseek timed out.</p>
        <button
          onClick={() => trigger.mutate(proteinId)}
          disabled={trigger.isPending}
          className="btn-primary text-xs"
        >
          {trigger.isPending ? <><div className="spinner" /> Retrying...</> : '↺ Retry Search'}
        </button>
      </div>
    );
  }

  if (data?.status === 'completed') {
    // Extract alignments from Foldseek's nested JSON structure:
    // { results: [{ db: "afdb50", alignments: [[{target, seqId, prob, eval, ...}]] }, ...] }
    const extractAlignments = (d: any): any[] => {
      if (!d || typeof d !== 'object') return [];

      // The actual Foldseek structure: results[] -> alignments[][] 
      if (Array.isArray(d.results)) {
        const all: any[] = [];
        for (const dbResult of d.results) {
          const dbName = dbResult.db || '';
          if (Array.isArray(dbResult.alignments)) {
            for (const alnGroup of dbResult.alignments) {
              if (Array.isArray(alnGroup)) {
                for (const aln of alnGroup) {
                  all.push({ ...aln, _db: dbName });
                }
              } else if (alnGroup && typeof alnGroup === 'object') {
                all.push({ ...alnGroup, _db: dbName });
              }
            }
          }
        }
        if (all.length > 0) return all;
      }

      // Fallback: if it's already a flat array
      if (Array.isArray(d)) return d;
      
      // Fallback: try any array-valued key
      for (const k of Object.keys(d)) {
        if (Array.isArray(d[k]) && d[k].length > 0 && typeof d[k][0] === 'object') {
          return d[k];
        }
      }
      return [];
    };

    const list = extractAlignments(data.motifs);

    if (!list || list.length === 0) {
      return <EmptyState><p className="text-sm">No structural homologs found in the database.</p></EmptyState>;
    }

    return (
      <div>
        <p className="text-xs text-gray-500 mb-3">
          Top {Math.min(list.length, 15)} structural hits. Click any target to view the structure.
        </p>
        <div className="overflow-x-auto">
          <table className="data-table">
            <thead>
              <tr>
                <th>Target</th>
                <th>Database</th>
                <th>Probability</th>
                <th>E-value</th>
                <th>Seq. Identity</th>
                <th>Aln. Length</th>
              </tr>
            </thead>
            <tbody>
              {list.slice(0, 15).map((row: any, i: number) => {
                const target = row.target || row.name || '';
                const isAF = target.startsWith('AF-');
                let link = '';
                if (isAF) {
                  const parts = target.split('-');
                  if (parts[1]) link = `https://alphafold.ebi.ac.uk/entry/${parts[1]}`;
                } else if (target.length >= 4) {
                  link = `https://www.rcsb.org/structure/${target.substring(0, 4).toUpperCase()}`;
                }
                const prob = row.prob !== undefined ? Number(row.prob) : null;
                const eVal = row.eval !== undefined ? Number(row.eval) : null;
                const fident = row.seqId !== undefined ? Number(row.seqId) : null;
                const alnlen = row.alnLength || 'N/A';

                return (
                  <tr key={i}>
                    <td className="font-mono font-bold text-[var(--color-primary)]">
                      {link ? (
                        <a href={link} target="_blank" rel="noreferrer" className="hover:underline flex items-center gap-1">
                          {target.slice(0, 30)}{target.length > 30 ? '…' : ''}
                          <svg className="w-3 h-3 opacity-50" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14" />
                          </svg>
                        </a>
                      ) : target}
                    </td>
                    <td>
                      <span className={`badge-score ${(row._db || '').includes('afdb') || isAF ? 'bg-purple-100 text-purple-800' : 'bg-blue-100 text-blue-800'}`}>
                        {(row._db || '').includes('afdb') || isAF ? 'AlphaFold' : 'PDB'}
                      </span>
                    </td>
                    <td>{prob !== null ? prob.toFixed(3) : 'N/A'}</td>
                    <td className="font-mono text-xs">{eVal !== null ? eVal.toExponential(2) : 'N/A'}</td>
                    <td>
                      {fident !== null ? (
                        <div>
                          <span className="font-bold">{fident.toFixed(1)}%</span>
                          <ScoreBar value={fident} max={100} color="bg-green-500" />
                        </div>
                      ) : 'N/A'}
                    </td>
                    <td>{alnlen}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </div>
    );
  }

  return null;
}

// ─── Tab: Protein Interactions (UniProt IntAct) ──────────────────────────────

function InteractionsTab({ proteinId, uniprotId }: { proteinId: number, uniprotId?: string, taxonId?: number | string }) {
  const { data, isPending, isError, error } = useInteractions(proteinId);

  if (isPending) {
    return <LoadingState message="Fetching curated protein interactions from IntAct / UniProt..." />;
  }

  if (isError) {
    const msg = (error as any)?.response?.data?.detail || 'Could not load interaction data.';
    return <ErrorState message={msg} />;
  }

  // Filter out NO_DATA sentinel rows
  const realInteractions = (data?.interactions || []).filter((i: any) => i.partner_string_id !== 'NO_DATA');
  const hasNoData = realInteractions.length === 0;

  if (hasNoData) {
    return (
      <EmptyState>
        <p className="text-sm font-semibold">No curated interactions found</p>
        <p className="text-xs text-gray-400 mt-1">
          No experimentally-confirmed interaction partners found for this protein.
          Many venom toxins are studied in isolation; check the UniProt entry for functional notes.
        </p>
        {uniprotId && (
          <a
            href={`https://www.uniprot.org/uniprot/${uniprotId}#interaction`}
            target="_blank" rel="noreferrer"
            className="mt-3 inline-block text-xs text-[var(--color-primary)] hover:underline"
          >
            View on UniProt ↗
          </a>
        )}
      </EmptyState>
    );
  }

  const MAX_SCORE = 1000;

  return (
    <div>
      <div className="flex items-center justify-between mb-3">
        <p className="text-xs text-gray-500">
          {realInteractions.length} interaction partner{realInteractions.length !== 1 ? 's' : ''} from{' '}
          <span className="font-semibold">UniProt IntAct + function annotations</span>.
        </p>
        {uniprotId && (
          <a
            href={`https://www.uniprot.org/uniprot/${uniprotId}#interaction`}
            target="_blank" rel="noreferrer"
            className="text-xs text-[var(--color-primary)] hover:underline shrink-0 ml-3"
          >
            View on UniProt ↗
          </a>
        )}
      </div>
      <div className="overflow-x-auto">
        <table className="data-table">
          <thead>
            <tr>
              <th>Partner Gene</th>
              <th>UniProt ID</th>
              <th>Source</th>
              <th>Score</th>
              <th>Confidence</th>
            </tr>
          </thead>
          <tbody>
            {realInteractions.map((ix: any, i: number) => {
              const score = ix.combined_score || 0;
              const confidence = score >= 700 ? { label: 'High', cls: 'bg-green-100 text-green-800' }
                : score >= 400 ? { label: 'Medium', cls: 'bg-yellow-100 text-yellow-800' }
                : { label: 'Low', cls: 'bg-gray-100 text-gray-600' };

              // partner_string_id now holds a UniProt accession from IntAct
              const partnerAcc = ix.partner_string_id || '';
              const uniprotLink = partnerAcc && partnerAcc.match(/^[A-Z][0-9][A-Z0-9]{3}[0-9]|[A-Z]{1,3}[0-9]{5}$/)
                ? `https://www.uniprot.org/uniprot/${partnerAcc}`
                : `https://www.ebi.ac.uk/intact/search?query=${encodeURIComponent(partnerAcc)}`;

              return (
                <tr key={i}>
                  <td className="font-bold text-[var(--color-primary)]">
                    <a href={uniprotLink} target="_blank" rel="noreferrer" className="hover:underline">
                      {ix.partner_name || partnerAcc}
                    </a>
                  </td>
                  <td className="font-mono text-xs">
                    <a href={`https://www.uniprot.org/uniprot/${partnerAcc}`} target="_blank" rel="noreferrer" className="hover:underline text-gray-500">
                      {partnerAcc}
                    </a>
                  </td>
                  <td>
                    <span className="badge-score bg-indigo-100 text-indigo-800">IntAct</span>
                  </td>
                  <td>
                    <span className="font-bold">{score}</span>
                    <ScoreBar value={score} max={MAX_SCORE} color="bg-indigo-500" />
                  </td>
                  <td>
                    <span className={`badge-score ${confidence.cls}`}>{confidence.label}</span>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// ─── Tab: Ligands (BindingDB) ─────────────────────────────────────────────────

function AffinityStrengthBar({ value }: { value: number }) {
  // Lower nM = better. Color-code: <10 nM = green, <100 = yellow, <1000 = orange, >1000 = gray
  const label = value < 10 ? 'Potent' : value < 100 ? 'Strong' : value < 1000 ? 'Moderate' : 'Weak';
  const labelCls = value < 10 ? 'text-green-700' : value < 100 ? 'text-lime-700' : value < 1000 ? 'text-yellow-700' : 'text-gray-500';
  return (
    <div className="flex items-center gap-2">
      <span className={`font-bold font-mono text-sm ${labelCls}`}>{value} nM</span>
      <span className={`badge-score text-xs ${value < 10 ? 'bg-green-100 text-green-800' : value < 100 ? 'bg-lime-100 text-lime-800' : value < 1000 ? 'bg-yellow-100 text-yellow-800' : 'bg-gray-100 text-gray-600'}`}>{label}</span>
    </div>
  );
}

function LigandsTab({ proteinId }: { proteinId: number }) {
  const { data, isPending, isError, error } = useLigands(proteinId);

  if (isPending) {
    return <LoadingState message="Fetching binding affinity data from BindingDB..." />;
  }

  if (isError) {
    const msg = (error as any)?.response?.data?.detail || 'Could not load ligand data.';
    return <ErrorState message={msg} />;
  }

  // Filter out NO_DATA sentinel rows
  const realLigands = (data?.ligands || []).filter((l: any) => l.monomer_id !== 'NO_DATA');
  const hasNoData = realLigands.length === 0;

  if (hasNoData) {
    return (
      <EmptyState>
        <p className="text-sm font-semibold">No binding data found</p>
        <p className="text-xs text-gray-400 mt-1">
          No measured binding affinities (BindingDB) or co-crystallized ligands (PDB) found for this protein.
        </p>
      </EmptyState>
    );
  }

  // Separate PDB co-crystal ligands from BindingDB affinity data
  const pdbLigands = realLigands.filter((l: any) => l.monomer_id?.startsWith('PDB:'));
  const bindingLigands = [...realLigands]
    .filter((l: any) => !l.monomer_id?.startsWith('PDB:'))
    .sort((a: any, b: any) => (a.affinity_value || 0) - (b.affinity_value || 0));

  return (
    <div className="space-y-6">
      {/* BindingDB affinity data */}
      {bindingLigands.length > 0 && (
        <div>
          <h4 className="text-xs font-semibold uppercase tracking-wider text-gray-500 mb-3">
            📊 Binding Affinity Data <span className="font-normal normal-case">(BindingDB) — {bindingLigands.length} compound{bindingLigands.length !== 1 ? 's' : ''}</span>
          </h4>
          <div className="overflow-x-auto">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Compound</th>
                  <th>Assay</th>
                  <th>Affinity</th>
                  <th>SMILES</th>
                  <th>Links</th>
                </tr>
              </thead>
              <tbody>
                {bindingLigands.map((lig: any, i: number) => {
                  const bdLink = `https://www.bindingdb.org/rwd/bind/chemsearch/marvin/MolStructure.jsp?monomerid=${lig.monomer_id}`;
                  const pubchemLink = `https://pubchem.ncbi.nlm.nih.gov/compound/${lig.monomer_id}`;
                  return (
                    <tr key={i}>
                      <td className="font-mono font-bold text-[var(--color-primary)]">BDB-{lig.monomer_id}</td>
                      <td>
                        <span className={`badge-score ${
                          lig.affinity_type === 'Ki' ? 'bg-blue-100 text-blue-800'
                          : lig.affinity_type === 'IC50' ? 'bg-purple-100 text-purple-800'
                          : lig.affinity_type === 'Kd' ? 'bg-teal-100 text-teal-800'
                          : 'bg-gray-100 text-gray-700'
                        }`}>{lig.affinity_type}</span>
                      </td>
                      <td><AffinityStrengthBar value={lig.affinity_value} /></td>
                      <td className="font-mono text-xs max-w-[160px] truncate text-gray-500" title={lig.smiles || ''}>
                        {lig.smiles ? lig.smiles.slice(0, 32) + (lig.smiles.length > 32 ? '…' : '') : '—'}
                      </td>
                      <td className="space-x-2 whitespace-nowrap">
                        <a href={bdLink} target="_blank" rel="noreferrer" className="text-xs text-[var(--color-primary)] hover:underline">BDB ↗</a>
                        <a href={pubchemLink} target="_blank" rel="noreferrer" className="text-xs text-gray-500 hover:underline">PubChem ↗</a>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* PDB co-crystal ligands */}
      {pdbLigands.length > 0 && (
        <div>
          <h4 className="text-xs font-semibold uppercase tracking-wider text-gray-500 mb-3">
            🔬 Co-Crystallized Ligands <span className="font-normal normal-case">(PDB structures) — {pdbLigands.length} compound{pdbLigands.length !== 1 ? 's' : ''}</span>
          </h4>
          <div className="overflow-x-auto">
            <table className="data-table">
              <thead>
                <tr>
                  <th>PDB Code</th>
                  <th>Type</th>
                  <th>SMILES</th>
                  <th>Links</th>
                </tr>
              </thead>
              <tbody>
                {pdbLigands.map((lig: any, i: number) => {
                  const code = lig.monomer_id.replace('PDB:', '');
                  const rcsbLink = `https://www.rcsb.org/ligand/${code}`;
                  const pubchemLink = `https://pubchem.ncbi.nlm.nih.gov/#query=${encodeURIComponent(code)}`;
                  return (
                    <tr key={i}>
                      <td className="font-mono font-bold text-[var(--color-primary)]">
                        <a href={rcsbLink} target="_blank" rel="noreferrer" className="hover:underline">{code}</a>
                      </td>
                      <td>
                        <span className="badge-score bg-emerald-100 text-emerald-800">co-crystal</span>
                      </td>
                      <td className="font-mono text-xs max-w-[200px] truncate text-gray-500" title={lig.smiles || ''}>
                        {lig.smiles ? lig.smiles.slice(0, 40) + (lig.smiles.length > 40 ? '…' : '') : '—'}
                      </td>
                      <td className="space-x-2 whitespace-nowrap">
                        <a href={rcsbLink} target="_blank" rel="noreferrer" className="text-xs text-[var(--color-primary)] hover:underline">RCSB ↗</a>
                        <a href={pubchemLink} target="_blank" rel="noreferrer" className="text-xs text-gray-500 hover:underline">PubChem ↗</a>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  );
}

// ─── Main Panel ──────────────────────────────────────────────────────────────

const TABS: { id: Tab; label: string; icon: string }[] = [
  { id: 'pockets', label: 'Binding Pockets', icon: '🔵' },
  { id: 'structural', label: 'Structural Similarity', icon: '🧬' },
  { id: 'interactions', label: 'Interactions', icon: '🕸️' },
  { id: 'ligands', label: 'Ligands', icon: '💊' },
];

export default function AnalysisPanel({ proteinId, uniprotId, taxonId }: AnalysisPanelProps) {
  const [activeTab, setActiveTab] = useState<Tab>('pockets');

  return (
    <div className="card">
      <div className="card-header">Structure and Structural Features</div>

      {/* Tab Bar */}
      <div className="flex border-b border-gray-200 bg-white overflow-x-auto">
        {TABS.map(tab => (
          <button
            key={tab.id}
            className={`tab-btn ${activeTab === tab.id ? 'active' : ''}`}
            onClick={() => setActiveTab(tab.id)}
          >
            <span className="mr-1.5">{tab.icon}</span>
            {tab.label}
          </button>
        ))}
      </div>

      {/* Tab Content */}
      <div className="p-5">
        {activeTab === 'pockets' && <PocketsTab proteinId={proteinId} />}
        {activeTab === 'structural' && <StructuralTab proteinId={proteinId} />}
        {activeTab === 'interactions' && <InteractionsTab proteinId={proteinId} uniprotId={uniprotId} taxonId={taxonId} />}
        {activeTab === 'ligands' && <LigandsTab proteinId={proteinId} />}
      </div>
    </div>
  );
}
