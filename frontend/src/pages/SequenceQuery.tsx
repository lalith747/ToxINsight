import React, { useState } from 'react';
import { useMutation } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { apiClient } from '../api/client';
import { InfoTile } from '../components/ui/InfoTile';

export default function SequenceQuery() {
  const [sequence, setSequence] = useState('');
  const searchMutation = useMutation({
    mutationFn: async (seq: string) => {
      const res = await apiClient.post('/query/sequence', { sequence: seq });
      return res.data;
    },
  });

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!sequence.trim()) return;
    searchMutation.mutate(sequence);
  };

  return (
    <div className="max-w-4xl mx-auto flex flex-col gap-6">
      <h1 className="text-2xl font-bold text-gray-800 border-b border-gray-300 pb-2">Sequence Query (BLAST)</h1>
      
      <form onSubmit={handleSubmit} className="flex flex-col gap-4 bg-white p-6 border border-gray-300 shadow-sm">
        <label htmlFor="sequence" className="font-bold text-gray-700">Enter Amino Acid Sequence</label>
        <p className="text-sm text-gray-500">
          Search the database for exact matches or similar proteins. 
          Only standard amino acid characters are allowed.
        </p>
        <textarea
          id="sequence"
          value={sequence}
          onChange={(e) => setSequence(e.target.value)}
          placeholder="e.g. MKVLILACLVALALARELEERQAEEQLENG..."
          className="w-full h-40 p-4 font-mono text-sm border border-gray-300 focus:outline-none focus:ring-2 focus:ring-blue-500 bg-gray-50 uppercase"
          spellCheck={false}
        />
        <div className="flex justify-end">
          <button 
            type="submit"
            disabled={searchMutation.isPending || !sequence.trim()}
            className="bg-[#2c3e50] text-white px-6 py-2 font-bold hover:bg-[#34495e] disabled:opacity-50"
          >
            {searchMutation.isPending ? 'Searching...' : 'Search Sequence'}
          </button>
        </div>
      </form>

      {/* Results Display */}
      {searchMutation.isError && (
        <div className="p-4 bg-red-50 border border-red-500 text-red-700 font-bold shadow-sm">
          Error: {(searchMutation.error as any)?.response?.data?.detail || searchMutation.error.message}
        </div>
      )}

      {searchMutation.isSuccess && searchMutation.data && (
        <InfoTile title="Search Results" headerClassName="bg-[#f0f0f0] text-gray-800 border-b border-gray-300">
          
          {searchMutation.data.match_type === 'exact_local' && (
            <div className="p-4 bg-green-50 border border-green-400">
              <h3 className="font-bold text-green-800 mb-2">Exact Match Found!</h3>
              <p className="text-sm text-gray-700 mb-4">
                This sequence exists in the local database.
              </p>
              <table className="w-full text-left text-sm border-collapse bg-white">
                <tbody>
                  <tr className="border border-gray-200"><th className="p-2 w-1/3 bg-gray-50 border-r border-gray-200">UniProt ID</th><td className="p-2 font-mono">{searchMutation.data.uniprot_id}</td></tr>
                  <tr className="border border-gray-200"><th className="p-2 w-1/3 bg-gray-50 border-r border-gray-200">Name</th><td className="p-2">{searchMutation.data.name}</td></tr>
                  <tr className="border border-gray-200"><th className="p-2 w-1/3 bg-gray-50 border-r border-gray-200">Structure</th><td className="p-2">{searchMutation.data.structure?.status}</td></tr>
                </tbody>
              </table>
              <div className="mt-4">
                <Link to={`/proteins/${searchMutation.data.uniprot_id}`} className="bg-blue-600 text-white px-4 py-2 font-bold hover:bg-blue-700 inline-block text-sm">
                  View Protein Details
                </Link>
              </div>
            </div>
          )}

          {searchMutation.data.match_type === 'exact_remote' && (
            <div className="p-4 bg-blue-50 border border-blue-400">
              <h3 className="font-bold text-blue-800 mb-2">Exact Match Found (Remote)</h3>
              <p className="text-sm text-gray-700 mb-2">
                {searchMutation.data.message}
              </p>
              <p className="text-sm text-gray-700">
                <strong>UniProt ID:</strong> {searchMutation.data.uniprot_id} <br/>
                <strong>Source:</strong> {searchMutation.data.source}
              </p>
            </div>
          )}

          {searchMutation.data.match_type === 'similarity_fallback' && (
            <div className="p-4">
              <p className="text-sm text-gray-700 mb-4 font-bold text-yellow-700 bg-yellow-50 p-2 border border-yellow-400">
                {searchMutation.data.message}
              </p>
              <div className="overflow-x-auto">
                <table className="w-full text-left text-sm text-gray-700 border-collapse">
                  <thead className="bg-gray-100 border-b border-gray-300 font-bold">
                    <tr>
                      <th className="p-2 border-r border-gray-300">Score</th>
                      <th className="p-2 border-r border-gray-300">Identity</th>
                      <th className="p-2 border-r border-gray-300">Protein</th>
                      <th className="p-2 text-right">E-value</th>
                    </tr>
                  </thead>
                  <tbody>
                    {searchMutation.data.matches?.map((match: any, idx: number) => (
                      <tr key={idx} className={`border-b border-gray-200 ${idx % 2 === 0 ? 'bg-white' : 'bg-gray-50'}`}>
                        <td className="p-2 border-r border-gray-300 font-medium text-blue-600">{match.score?.toFixed(1)}</td>
                        <td className="p-2 border-r border-gray-300">{(match.identity * 100).toFixed(1)}%</td>
                        <td className="p-2 border-r border-gray-300">
                          {match.uniprot_id ? (
                            <Link to={`/proteins/${match.uniprot_id}`} className="text-blue-600 hover:underline">{match.uniprot_id}</Link>
                          ) : (
                            match.target_id
                          )}
                        </td>
                        <td className="p-2 text-right font-mono text-xs">{match.e_value?.toExponential(2)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

        </InfoTile>
      )}
    </div>
  );
}
