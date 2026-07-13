import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface Ligand {
  id: number;
  protein_id: number;
  monomer_id: string;
  smiles?: string;
  affinity_type: string;
  affinity_value: number;
  affinity_unit: string;
  fetched_at: string;
  status: string;
}

export interface LigandsResponse {
  protein_id: number;
  note?: string;
  ligands: Ligand[];
}

export function useLigands(proteinId: number) {
  return useQuery<LigandsResponse>({
    queryKey: ['ligands', proteinId],
    queryFn: async () => {
      const res = await apiClient.get(`/proteins/${proteinId}/ligands`);
      return res.data;
    },
    staleTime: 1000 * 60 * 5,
    retry: false,
  });
}
