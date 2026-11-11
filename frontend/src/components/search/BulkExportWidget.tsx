import { useState, useMemo } from 'react';
import { apiClient } from '../../api/client';
import { Download, FileText, Hash } from 'lucide-react';

export default function BulkExportWidget() {
  const [rawInput, setRawInput] = useState('');
  const [isExporting, setIsExporting] = useState<'fasta' | 'csv' | null>(null);

  // Parse IDs: split by newlines, commas, spaces — deduplicate and trim
  const ids = useMemo(() => {
    const parts = rawInput.split(/[\n,;\s]+/).map(s => s.trim().toUpperCase()).filter(Boolean);
    return [...new Set(parts)];
  }, [rawInput]);

  const handleExport = async (format: 'fasta' | 'csv') => {
    if (ids.length === 0) return;
    setIsExporting(format);
    try {
      const response = await apiClient.post(`/downloads/${format}`, { uniprot_ids: ids }, {
        responseType: 'blob',
      });
      const blob = new Blob([response.data], { type: format === 'csv' ? 'text/csv' : 'text/plain' });
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `toxinsight_export_${ids.length}_proteins.${format === 'fasta' ? 'fasta' : 'csv'}`;
      document.body.appendChild(a);
      a.click();
      window.URL.revokeObjectURL(url);
      document.body.removeChild(a);
    } catch (err) {
      console.error(`Failed to export ${format}:`, err);
      alert(`Export failed. Please check the IDs and try again.`);
    } finally {
      setIsExporting(null);
    }
  };

  return (
    <div className="border border-gray-200 bg-white rounded-sm overflow-hidden">
      <div className="bg-[#1e2d3d] px-4 py-2.5">
        <h3 className="text-sm font-bold text-white flex items-center gap-2">
          <Download className="w-3.5 h-3.5" />
          Export by UniProt ID
        </h3>
      </div>
      <div className="p-4">
        <p className="text-xs text-gray-500 mb-2">
          Paste UniProt IDs (one per line, or comma-separated). Only listed proteins will be exported.
        </p>
        <textarea
          className="w-full h-32 text-xs font-mono border border-gray-300 rounded p-2 resize-none focus:outline-none focus:ring-1 focus:ring-[var(--color-primary)] placeholder-gray-300"
          placeholder={`P0DKR2\nQ9W7S6\nA0A0U1RQX7`}
          value={rawInput}
          onChange={e => setRawInput(e.target.value)}
        />
        <div className="flex items-center justify-between mt-1.5 mb-3">
          <span className="text-[10px] text-gray-400 flex items-center gap-1">
            <Hash className="w-3 h-3" />
            {ids.length} valid ID{ids.length !== 1 ? 's' : ''} detected
          </span>
          {rawInput && (
            <button
              onClick={() => setRawInput('')}
              className="text-[10px] text-gray-400 hover:text-red-500 transition-colors"
            >
              Clear
            </button>
          )}
        </div>
        <div className="flex flex-col gap-2">
          <button
            onClick={() => handleExport('fasta')}
            disabled={ids.length === 0 || isExporting !== null}
            className="w-full flex items-center justify-center gap-2 bg-[#1e2d3d] text-white py-2 px-4 text-xs font-bold hover:bg-[#2c3e50] disabled:opacity-40 disabled:cursor-not-allowed transition-colors rounded-sm"
          >
            <FileText className="w-3.5 h-3.5" />
            {isExporting === 'fasta' ? 'Exporting...' : 'Export FASTA'}
          </button>
          <button
            onClick={() => handleExport('csv')}
            disabled={ids.length === 0 || isExporting !== null}
            className="w-full flex items-center justify-center gap-2 bg-amber-500 text-white py-2 px-4 text-xs font-bold hover:bg-amber-600 disabled:opacity-40 disabled:cursor-not-allowed transition-colors rounded-sm"
          >
            <Download className="w-3.5 h-3.5" />
            {isExporting === 'csv' ? 'Exporting...' : 'Export CSV'}
          </button>
        </div>
      </div>
    </div>
  );
}
