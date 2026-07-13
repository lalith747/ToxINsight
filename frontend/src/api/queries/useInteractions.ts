import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface Interaction {
  partner_string_id: string;
  partner_name: string;
  combined_score: number;
  experimental_score: number;
  database_score: number;
  textmining_score: number;
}

export interface InteractionsResponse {
  protein_id: number;
  note?: string;
  interactions: Interaction[];
}

export function useInteractions(proteinId: number) {
  return useQuery<InteractionsResponse>({
    queryKey: ['interactions', proteinId],
    queryFn: async () => {
      const res = await apiClient.get(`/proteins/${proteinId}/interactions`);
      return res.data;
    },
    staleTime: 1000 * 60 * 5,
    retry: false,
  });
}
