import { useState } from 'react';
import { type SearchFilters } from '../../api/queries/useSearch';
import { apiClient } from '../../api/client';

interface BulkExportWidgetProps {
  filters: SearchFilters;
}

export default function BulkExportWidget({ filters }: BulkExportWidgetProps) {
  const [isExporting, setIsExporting] = useState<'fasta' | 'csv' | null>(null);

  const handleExport = async (format: 'fasta' | 'csv') => {
    setIsExporting(format);
    try {
      const response = await apiClient.post(`/downloads/${format}`, filters, {
        responseType: 'blob', // Important for downloading files
      });

      // Create a blob URL and trigger download
      const blob = new Blob([response.data], { type: format === 'csv' ? 'text/csv' : 'text/plain' });
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = `venomscope_export.${format}`;
      document.body.appendChild(a);
      a.click();
      window.URL.revokeObjectURL(url);
      document.body.removeChild(a);
    } catch (err) {
      console.error(`Failed to export ${format}:`, err);
      alert(`Failed to export ${format}. Please try again.`);
    } finally {
      setIsExporting(null);
    }
  };

  return (
    <div className="mt-4 border border-gray-300 bg-white p-4">
      <h3 className="font-bold text-gray-800 mb-3 border-b border-gray-300 pb-2">Bulk Export</h3>
      <p className="text-xs text-gray-600 mb-4">
        Export the current filtered results. Limit 5,000 records per export.
      </p>
      
      <div className="flex flex-col gap-2">
        <button
          onClick={() => handleExport('fasta')}
          disabled={isExporting !== null}
          className="w-full bg-[#2c3e50] text-white py-2 px-4 text-sm font-bold hover:bg-[#34495e] disabled:opacity-50 transition-colors"
        >
          {isExporting === 'fasta' ? 'Exporting FASTA...' : 'Export FASTA (.txt)'}
        </button>
        
        <button
          onClick={() => handleExport('csv')}
          disabled={isExporting !== null}
          className="w-full bg-[#f39c12] text-white py-2 px-4 text-sm font-bold hover:bg-[#d68910] disabled:opacity-50 transition-colors"
        >
          {isExporting === 'csv' ? 'Exporting CSV...' : 'Export CSV (.csv)'}
        </button>
      </div>
    </div>
  );
}
