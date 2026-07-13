import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface TaxonomyStat {
  name: string;
  species_count: number;
  protein_count: number;
}

export function useTaxonomyFamilies() {
  return useQuery<TaxonomyStat[]>({
    queryKey: ['taxonomy', 'families'],
    queryFn: async () => {
      const response = await apiClient.get('/taxonomy/families');
      return response.data;
    },
  });
}

export function useTaxonomyGenera() {
  return useQuery<TaxonomyStat[]>({
    queryKey: ['taxonomy', 'genera'],
    queryFn: async () => {
      const response = await apiClient.get('/taxonomy/genera');
      return response.data;
    },
  });
}
