import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface AnalysisStatusResponse {
  status: 'pending' | 'completed' | 'failed';
  job_id?: string;
  computed_at?: string;
}

export interface PocketAnalysisResponse extends AnalysisStatusResponse {
  pockets?: any[];
}

export interface MotifAnalysisResponse extends AnalysisStatusResponse {
  motifs?: any[];
}

// DoGSite3 Pockets
export function usePockets(proteinId: number) {
  return useQuery<PocketAnalysisResponse>({
    queryKey: ['pockets', proteinId],
    queryFn: async () => {
      const res = await apiClient.get(`/analysis/pockets/${proteinId}`);
      return res.data;
    },
    // Only poll while job is actively pending — stop on 404 (not started), completed, or failed
    refetchInterval: (query) => {
      if (query.state.error) return false;           // 404 = not started, stop
      const status = query.state.data?.status;
      if (status === 'completed' || status === 'failed') return false;
      if (status === 'pending') return 3000;         // actively running, poll
      return false;                                  // unknown state, stop
    },
    retry: false,
    staleTime: 0,
  });
}

export function useTriggerPockets() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async (proteinId: number) => {
      const res = await apiClient.post(`/analysis/pockets/${proteinId}`);
      return res.data;
    },
    onSuccess: (_, proteinId) => {
      // Clear error state so the query re-fetches and starts polling
      queryClient.resetQueries({ queryKey: ['pockets', proteinId] });
    },
  });
}

// Foldseek Motifs
export function useMotifs(proteinId: number) {
  return useQuery<MotifAnalysisResponse>({
    queryKey: ['motifs', proteinId],
    queryFn: async () => {
      const res = await apiClient.get(`/analysis/motifs/${proteinId}`);
      return res.data;
    },
    refetchInterval: (query) => {
      if (query.state.error) return false;
      const status = query.state.data?.status;
      if (status === 'completed' || status === 'failed') return false;
      if (status === 'pending') return 3000;
      return false;
    },
    retry: false,
    staleTime: 0,
  });
}

export function useTriggerMotifs() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: async (proteinId: number) => {
      const res = await apiClient.post(`/analysis/motifs/${proteinId}`);
      return res.data;
    },
    onSuccess: (_, proteinId) => {
      queryClient.resetQueries({ queryKey: ['motifs', proteinId] });
    },
  });
}
