import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface FamilyStat {
  code: string;
  name: string;
  protein_count: number;
}

export interface DashboardStats {
  total_proteins: number;
  total_structures: number;
  total_species: number;
  families: FamilyStat[];
}

export function useStats() {
  return useQuery<DashboardStats>({
    queryKey: ['stats'],
    queryFn: async () => {
      const response = await apiClient.get('/stats/');
      return response.data;
    },
  });
}
