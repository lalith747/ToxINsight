import { useQuery, useMutation } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface MSAJobResponse {
  job_id: string;
  status: string;
}

export interface MSAResultResponse {
  job_id: string;
  status: string;
  alignment: string | null;
  protein_ids: number[];
}

// Submit a new MSA job
export function useMSASubmit() {
  return useMutation<MSAJobResponse, Error, number[]>({
    mutationFn: async (proteinIds: number[]) => {
      const res = await apiClient.post('/msa/submit', { protein_ids: proteinIds });
      return res.data;
    },
  });
}

// Poll MSA job status — stops automatically on FINISHED, ERROR, FAILURE, or NOT_FOUND
export function useMSAStatus(jobId: string | null) {
  return useQuery<MSAJobResponse>({
    queryKey: ['msa-status', jobId],
    queryFn: async () => {
      const res = await apiClient.get(`/msa/status/${jobId}`);
      return res.data;
    },
    enabled: !!jobId,
    refetchInterval: (query) => {
      if (query.state.error) return false;
      const status = query.state.data?.status;
      if (!status) return false;
      // Stop polling on any terminal state
      if (['FINISHED', 'ERROR', 'FAILURE', 'NOT_FOUND'].includes(status)) return false;
      return 3000; // Poll every 3 seconds while RUNNING or QUEUED
    },
    retry: false,
    staleTime: 0,
  });
}

// Fetch the final alignment result — only fires when enabled (status is FINISHED)
export function useMSAResult(jobId: string | null, enabled: boolean) {
  return useQuery<MSAResultResponse>({
    queryKey: ['msa-result', jobId],
    queryFn: async () => {
      const res = await apiClient.get(`/msa/result/${jobId}`);
      return res.data;
    },
    enabled: !!jobId && enabled,
    staleTime: Infinity, // Result is immutable once cached
    retry: false,
  });
}
