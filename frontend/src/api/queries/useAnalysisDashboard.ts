import { useQuery } from '@tanstack/react-query';
import { apiClient } from '../client';

export interface PaginatedResponse<T> {
  total: number;
  page: number;
  size: number;
  pages: number;
  items: T[];
}

export interface AnalysisDashboardItem {
  protein_id: number;
  uniprot_id: string;
  name: string;
  has_structure: boolean;
  pockets_status: 'not_started' | 'pending' | 'completed' | 'failed';
  motifs_status: 'not_started' | 'pending' | 'completed' | 'failed';
  interactions_status: 'not_started' | 'pending' | 'completed' | 'failed';
  ligands_status: 'not_started' | 'pending' | 'completed' | 'failed';
}

export function useAnalysisDashboard(page: number = 1, limit: number = 50) {
  return useQuery<PaginatedResponse<AnalysisDashboardItem>>({
    queryKey: ['analysis_dashboard', page, limit],
    queryFn: async () => {
      const skip = (page - 1) * limit;
      const res = await apiClient.get('/analysis/dashboard', {
        params: { skip, limit }
      });
      return res.data;
    },
    staleTime: 1000 * 60, // Cache for 1 minute
  });
}
