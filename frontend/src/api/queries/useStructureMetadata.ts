import { useQuery } from '@tanstack/react-query';
import axios from 'axios';

export function useStructureMetadata(pdbId?: string | null) {
  return useQuery({
    queryKey: ['rcsb', pdbId],
    queryFn: async () => {
      if (!pdbId) return null;
      const res = await axios.get(`https://data.rcsb.org/rest/v1/core/entry/${pdbId.toUpperCase()}`);
      return res.data;
    },
    enabled: !!pdbId,
    staleTime: 1000 * 60 * 60, // 1 hour
    retry: false
  });
}
