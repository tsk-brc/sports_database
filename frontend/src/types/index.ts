export interface Sport {
  id: number;
  name: string;
  code: string;
  description: string | null;
}

export interface Statistics {
  players_count: number;
  teams_count: number;
  daily_records_count: number;
  yearly_records_count: number;
}

export interface HomeData {
  sports: Sport[];
  statistics: Statistics;
} 