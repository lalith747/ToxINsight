import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useWorkspace, type SavedProtein, type Collection } from '../context/WorkspaceContext';
import { InfoTile } from '../components/ui/InfoTile';
import { Trash2, Download, Dna, GitCompare, FolderPlus, Pencil, Check, X, ChevronRight, BookmarkX } from 'lucide-react';

// ─── FASTA / CSV export helpers ───────────────────────────────────────────────

function downloadCsv(proteins: SavedProtein[]) {
  const header = 'UniProt ID,Name,Species,Family,Length (aa),Saved At';
  const rows = proteins.map(p =>
    [
      p.uniprot_id,
      `"${p.name.replace(/"/g, '""')}"`,
      `"${p.species_scientific_name}"`,
      `"${p.family_name ?? ''}"`,
      p.sequence_length,
      new Date(p.savedAt).toISOString(),
    ].join(',')
  );
  const csv = [header, ...rows].join('\n');
  const blob = new Blob([csv], { type: 'text/csv' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = 'toxinsight_workspace.csv';
  a.click();
  URL.revokeObjectURL(url);
}

// ─── Sub-components ───────────────────────────────────────────────────────────

function CollectionHeader({
  collection,
  count,
  isActive,
  onClick,
  onRename,
  onDelete,
}: {
  collection: Collection;
  count: number;
  isActive: boolean;
  onClick: () => void;
  onRename: (name: string) => void;
  onDelete: () => void;
}) {
  const [editing, setEditing] = useState(false);
  const [draft, setDraft] = useState(collection.name);

  const commit = () => {
    if (draft.trim()) onRename(draft.trim());
    setEditing(false);
  };

  return (
    <div
      className={`flex items-center justify-between px-3 py-2.5 cursor-pointer border transition-colors ${
        isActive
          ? 'bg-[var(--color-primary)] text-white border-[var(--color-primary)]'
          : 'bg-white text-gray-700 border-gray-200 hover:bg-gray-50'
      }`}
      onClick={!editing ? onClick : undefined}
    >
      <div className="flex items-center gap-2 flex-1 min-w-0">
        {editing ? (
          <input
            autoFocus
            value={draft}
            onChange={e => setDraft(e.target.value)}
            onKeyDown={e => { if (e.key === 'Enter') commit(); if (e.key === 'Escape') setEditing(false); }}
            onClick={e => e.stopPropagation()}
            className="text-sm font-medium text-gray-900 border border-gray-300 px-1.5 py-0.5 flex-1 min-w-0 focus:outline-none focus:border-[var(--color-primary)]"
          />
        ) : (
          <span className="text-sm font-semibold truncate">{collection.name}</span>
        )}
        <span className={`text-xs font-bold px-1.5 py-0.5 rounded-full ${isActive ? 'bg-white/20 text-white' : 'bg-gray-100 text-gray-500'}`}>
          {count}
        </span>
      </div>

      <div className="flex items-center gap-1 ml-2 shrink-0" onClick={e => e.stopPropagation()}>
        {editing ? (
          <>
            <button onClick={commit} className={`p-1 rounded hover:bg-white/20 transition-colors`}><Check className="w-3.5 h-3.5" /></button>
            <button onClick={() => setEditing(false)} className={`p-1 rounded hover:bg-white/20 transition-colors`}><X className="w-3.5 h-3.5" /></button>
          </>
        ) : (
          <>
            {collection.id !== 'default' && (
              <>
                <button
                  onClick={() => setEditing(true)}
                  className={`p-1 rounded transition-colors ${isActive ? 'hover:bg-white/20 text-white/70 hover:text-white' : 'hover:bg-gray-200 text-gray-400 hover:text-gray-600'}`}
                  title="Rename collection"
                >
                  <Pencil className="w-3 h-3" />
                </button>
                <button
                  onClick={onDelete}
                  className={`p-1 rounded transition-colors ${isActive ? 'hover:bg-white/20 text-white/70 hover:text-white' : 'hover:bg-red-100 text-gray-400 hover:text-red-600'}`}
                  title="Delete collection"
                >
                  <Trash2 className="w-3 h-3" />
                </button>
              </>
            )}
          </>
        )}
      </div>
    </div>
  );
}

function ProteinRow({
  protein,
  collections,
  onRemove,
  onMove,
  isSelected,
  onToggleSelect,
}: {
  protein: SavedProtein;
  collections: Collection[];
  onRemove: () => void;
  onMove: (toCollectionId: string) => void;
  isSelected: boolean;
  onToggleSelect: () => void;
}) {
  const otherCollections = collections.filter(c => c.id !== protein.collectionId);

  return (
    <tr className={`border-b border-gray-100 hover:bg-gray-50 transition-colors ${isSelected ? 'bg-blue-50' : ''}`}>
      <td className="p-3">
        <input
          type="checkbox"
          checked={isSelected}
          onChange={onToggleSelect}
          className="w-4 h-4 accent-[var(--color-primary)] cursor-pointer"
        />
      </td>
      <td className="p-3">
        <Link
          to={`/proteins/${protein.uniprot_id}`}
          className="font-mono text-xs text-[var(--color-primary)] hover:underline font-bold"
        >
          {protein.uniprot_id}
        </Link>
      </td>
      <td className="p-3">
        <Link to={`/proteins/${protein.uniprot_id}`} className="text-sm font-medium text-gray-900 hover:text-[var(--color-primary)] hover:underline">
          {protein.name}
        </Link>
      </td>
      <td className="p-3 text-xs text-gray-500 italic">{protein.species_scientific_name}</td>
      <td className="p-3">
        {protein.family_code && (
          <span className="text-xs font-bold bg-[var(--color-primary)]/10 text-[var(--color-primary)] px-1.5 py-0.5">
            {protein.family_code}
          </span>
        )}
      </td>
      <td className="p-3 text-xs text-gray-500 font-mono">{protein.sequence_length} aa</td>
      <td className="p-3">
        <div className="flex items-center gap-1">
          {otherCollections.length > 0 && (
            <select
              onChange={e => { if (e.target.value) onMove(e.target.value); }}
              defaultValue=""
              className="text-xs border border-gray-300 bg-white px-1 py-0.5 text-gray-600 focus:outline-none focus:border-[var(--color-primary)] cursor-pointer"
              title="Move to another collection"
            >
              <option value="" disabled>Move to...</option>
              {otherCollections.map(c => (
                <option key={c.id} value={c.id}>{c.name}</option>
              ))}
            </select>
          )}
          <button
            onClick={onRemove}
            className="p-1 text-gray-400 hover:text-red-500 hover:bg-red-50 rounded transition-colors"
            title="Remove from collection"
          >
            <BookmarkX className="w-4 h-4" />
          </button>
        </div>
      </td>
    </tr>
  );
}

// ─── Main Workspace page ──────────────────────────────────────────────────────

export default function Workspace() {
  const {
    collections,
    proteins,
    removeProtein,
    moveProtein,
    createCollection,
    renameCollection,
    deleteCollection,
    getProteinsInCollection,
    clearCollection,
  } = useWorkspace();

  const navigate = useNavigate();
  const [activeCollectionId, setActiveCollectionId] = useState('default');
  const [selectedIds, setSelectedIds] = useState<number[]>([]);
  const [newCollectionName, setNewCollectionName] = useState('');
  const [showNewInput, setShowNewInput] = useState(false);

  const activeProteins = getProteinsInCollection(activeCollectionId);
  const activeSelected = selectedIds.filter(id =>
    activeProteins.some(p => p.id === id)
  );

  const toggleSelect = (id: number) => {
    setSelectedIds(prev =>
      prev.includes(id) ? prev.filter(x => x !== id) : [...prev, id]
    );
  };

  const toggleAll = () => {
    if (activeSelected.length === activeProteins.length) {
      setSelectedIds(prev => prev.filter(id => !activeProteins.some(p => p.id === id)));
    } else {
      const ids = activeProteins.map(p => p.id);
      setSelectedIds(prev => [...new Set([...prev, ...ids])]);
    }
  };

  const sendToMSA = () => {
    const ids = activeSelected.length > 0
      ? activeSelected
      : activeProteins.map(p => p.id);
    if (ids.length < 2) return alert('Select at least 2 proteins for MSA.');
    if (ids.length > 20) return alert('MSA supports up to 20 proteins at a time.');
    navigate(`/msa?ids=${ids.join(',')}`);
  };

  const sendToCompare = () => {
    const ids = activeSelected.length === 2
      ? activeSelected
      : activeProteins.slice(0, 2).map(p => p.id);
    if (ids.length !== 2) return alert('Select exactly 2 proteins to compare.');
    navigate(`/compare?id1=${ids[0]}&id2=${ids[1]}`);
  };

  const handleCreateCollection = () => {
    if (!newCollectionName.trim()) return;
    const c = createCollection(newCollectionName);
    setActiveCollectionId(c.id);
    setNewCollectionName('');
    setShowNewInput(false);
  };

  return (
    <div className="flex flex-col gap-4">
      {/* Breadcrumb */}
      <div className="flex items-center gap-2 text-sm text-gray-600 font-medium">
        <span className="text-gray-900 font-bold">My Workspace</span>
        <span className="text-gray-400 text-xs">— {proteins.length} saved protein{proteins.length !== 1 ? 's' : ''} across {collections.length} collection{collections.length !== 1 ? 's' : ''}</span>
      </div>

      <div className="flex gap-4 items-start">

        {/* ── LEFT: Collection sidebar ── */}
        <div className="w-52 shrink-0 flex flex-col gap-1">
          <div className="text-xs font-bold text-gray-500 uppercase tracking-widest px-1 mb-1">Collections</div>

          {collections.map(col => (
            <CollectionHeader
              key={col.id}
              collection={col}
              count={getProteinsInCollection(col.id).length}
              isActive={col.id === activeCollectionId}
              onClick={() => { setActiveCollectionId(col.id); setSelectedIds([]); }}
              onRename={name => renameCollection(col.id, name)}
              onDelete={() => {
                if (confirm(`Delete "${col.name}" and all its saved proteins?`)) {
                  deleteCollection(col.id);
                  setActiveCollectionId('default');
                }
              }}
            />
          ))}

          {/* New collection */}
          {showNewInput ? (
            <div className="flex gap-1 mt-1">
              <input
                autoFocus
                value={newCollectionName}
                onChange={e => setNewCollectionName(e.target.value)}
                onKeyDown={e => { if (e.key === 'Enter') handleCreateCollection(); if (e.key === 'Escape') setShowNewInput(false); }}
                placeholder="Collection name..."
                className="flex-1 text-xs border border-gray-300 px-2 py-1.5 focus:outline-none focus:border-[var(--color-primary)] min-w-0"
              />
              <button onClick={handleCreateCollection} className="bg-[var(--color-primary)] text-white px-2 py-1 text-xs font-bold hover:bg-blue-900 transition-colors">
                <Check className="w-3.5 h-3.5" />
              </button>
            </div>
          ) : (
            <button
              onClick={() => setShowNewInput(true)}
              className="flex items-center gap-1.5 px-3 py-2 text-xs font-medium text-gray-500 border border-dashed border-gray-300 hover:border-[var(--color-primary)] hover:text-[var(--color-primary)] transition-colors mt-1"
            >
              <FolderPlus className="w-3.5 h-3.5" /> New collection
            </button>
          )}
        </div>

        {/* ── RIGHT: Protein table ── */}
        <div className="flex-1 min-w-0">
          <InfoTile
            title={collections.find(c => c.id === activeCollectionId)?.name ?? 'Collection'}
            headerClassName="bg-[#f0f0f0] text-gray-800 border-b border-gray-300"
          >
            {/* Action bar */}
            <div className="flex items-center gap-2 mb-3 pb-3 border-b border-gray-200 flex-wrap">
              <span className="text-xs text-gray-500 font-medium">
                {activeSelected.length > 0
                  ? `${activeSelected.length} selected`
                  : `${activeProteins.length} protein${activeProteins.length !== 1 ? 's' : ''}`}
              </span>
              <div className="ml-auto flex gap-1.5 flex-wrap">
                <button
                  onClick={sendToMSA}
                  disabled={activeProteins.length < 2}
                  title="Send to Multiple Sequence Alignment"
                  className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-bold border border-[var(--color-primary)] text-[var(--color-primary)] hover:bg-[var(--color-primary)] hover:text-white transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                >
                  <Dna className="w-3.5 h-3.5" />
                  {activeSelected.length >= 2 ? `MSA (${activeSelected.length})` : 'Send to MSA'}
                </button>
                <button
                  onClick={sendToCompare}
                  disabled={activeProteins.length < 2}
                  title="Compare two proteins side-by-side"
                  className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-bold border border-gray-400 text-gray-600 hover:border-[var(--color-primary)] hover:text-[var(--color-primary)] transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                >
                  <GitCompare className="w-3.5 h-3.5" />
                  {activeSelected.length === 2 ? 'Compare (2)' : 'Compare'}
                </button>
                <button
                  onClick={() => downloadCsv(activeSelected.length > 0 ? activeProteins.filter(p => activeSelected.includes(p.id)) : activeProteins)}
                  disabled={activeProteins.length === 0}
                  className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-bold border border-gray-300 text-gray-600 hover:bg-gray-50 transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                >
                  <Download className="w-3.5 h-3.5" /> CSV
                </button>
                {activeProteins.length > 0 && (
                  <button
                    onClick={() => { if (confirm('Remove all proteins from this collection?')) { clearCollection(activeCollectionId); setSelectedIds([]); } }}
                    className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-bold border border-red-300 text-red-500 hover:bg-red-50 transition-colors"
                  >
                    <Trash2 className="w-3.5 h-3.5" /> Clear
                  </button>
                )}
              </div>
            </div>

            {activeProteins.length === 0 ? (
              <div className="py-16 text-center">
                <div className="text-gray-300 mb-3">
                  <svg className="w-12 h-12 mx-auto" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={1.5} d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10" />
                  </svg>
                </div>
                <p className="text-sm font-semibold text-gray-400 mb-1">This collection is empty</p>
                <p className="text-xs text-gray-400 mb-4">
                  Browse proteins and click the bookmark icon to save them here.
                </p>
                <Link
                  to="/search"
                  className="inline-flex items-center gap-1.5 bg-[var(--color-primary)] text-white px-4 py-2 text-sm font-bold hover:bg-blue-900 transition-colors"
                >
                  Browse Proteins <ChevronRight className="w-4 h-4" />
                </Link>
              </div>
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-sm">
                  <thead className="bg-gray-50 border-b border-gray-200">
                    <tr>
                      <th className="p-3 w-8">
                        <input
                          type="checkbox"
                          checked={activeSelected.length === activeProteins.length && activeProteins.length > 0}
                          onChange={toggleAll}
                          className="w-4 h-4 accent-[var(--color-primary)] cursor-pointer"
                        />
                      </th>
                      <th className="p-3 text-left text-xs font-bold text-gray-600 uppercase tracking-wide">Accession</th>
                      <th className="p-3 text-left text-xs font-bold text-gray-600 uppercase tracking-wide">Name</th>
                      <th className="p-3 text-left text-xs font-bold text-gray-600 uppercase tracking-wide">Species</th>
                      <th className="p-3 text-left text-xs font-bold text-gray-600 uppercase tracking-wide">Family</th>
                      <th className="p-3 text-left text-xs font-bold text-gray-600 uppercase tracking-wide">Length</th>
                      <th className="p-3 text-left text-xs font-bold text-gray-600 uppercase tracking-wide">Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {activeProteins.map(protein => (
                      <ProteinRow
                        key={`${protein.id}-${protein.collectionId}`}
                        protein={protein}
                        collections={collections}
                        onRemove={() => removeProtein(protein.id, activeCollectionId)}
                        onMove={toId => moveProtein(protein.id, activeCollectionId, toId)}
                        isSelected={activeSelected.includes(protein.id)}
                        onToggleSelect={() => toggleSelect(protein.id)}
                      />
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </InfoTile>

          {activeProteins.length > 0 && (
            <p className="text-xs text-gray-400 mt-2 px-1">
              Tip: Select proteins using the checkboxes, then use the action buttons above to run MSA, compare, or export.
            </p>
          )}
        </div>
      </div>
    </div>
  );
}
