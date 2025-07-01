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

// 新しい型定義
export interface Team {
  id: number;
  name: string;
  league: string;
  conference: string;
  division: string;
  sport_id: number;
}

export interface Player {
  id: number;
  name: string;
  position: string;
  birth_date: string;
  height: number | null;
  weight: number | null;
  sport_id: number;
  player_identifier: string | null;
  sport?: Sport;
  current_team?: Team;
  related_players?: Player[];
  cross_sport_career_stats?: Record<string, number | string | undefined>;
}

export interface PlayerTeam {
  id: number;
  player_id: number;
  team_id: number;
  start_date: string;
  end_date: string | null;
  team: Team;
}

export interface YearlyRecord {
  id: number;
  player_id: number;
  team_id: number;
  sport_id: number;
  year: number;
  games_played: number | null;
  stats: Record<string, number | string | undefined>;
  notes: string | null;
}

export interface DailyRecord {
  id: number;
  player_id: number;
  team_id: number;
  sport_id: number;
  game_date: string;
  stats: Record<string, number | string | undefined>;
  notes: string | null;
}

export interface BaseballPlayerData {
  players: Player[];
  teams: Team[];
  yearly_records: YearlyRecord[];
  daily_records: DailyRecord[];
}

export interface BaseballStats {
  batting?: {
    at_bats?: number;
    hits?: number;
    runs?: number;
    rbis?: number;
    home_runs?: number;
    stolen_bases?: number;
    walks?: number;
    strikeouts?: number;
    batting_average?: number;
  };
  pitching?: {
    innings_pitched?: number;
    hits_allowed?: number;
    runs_allowed?: number;
    earned_runs?: number;
    walks?: number;
    strikeouts?: number;
    wins?: number;
    losses?: number;
    era?: number;
    whip?: number;
  };
}

export interface NBAPlayerData {
  players: Player[];
  teams: Team[];
  yearly_records: YearlyRecord[];
  daily_records: DailyRecord[];
}

export interface NBAStats {
  games_played?: number;
  points?: number;
  rebounds?: number;
  offensive_rebounds?: number;
  defensive_rebounds?: number;
  assists?: number;
  steals?: number;
  blocks?: number;
  turnovers?: number;
  fouls?: number;
  field_goals_made?: number;
  field_goals_attempted?: number;
  field_goal_percentage?: number;
  three_pointers_made?: number;
  three_pointers_attempted?: number;
  three_point_percentage?: number;
  free_throws_made?: number;
  free_throws_attempted?: number;
  free_throw_percentage?: number;
  minutes_played?: number;
}

export interface NFLPlayerData {
  players: Player[];
  teams: Team[];
  yearly_records: YearlyRecord[];
  daily_records: DailyRecord[];
}

export interface NFLStats {
  games_played?: number;
  passing_yards?: number;
  passing_touchdowns?: number;
  passing_interceptions?: number;
  rushing_yards?: number;
  rushing_touchdowns?: number;
  receiving_yards?: number;
  receiving_touchdowns?: number;
  tackles?: number;
  sacks?: number;
  interceptions?: number;
  field_goals_made?: number;
  field_goals_attempted?: number;
  field_goal_percentage?: number;
  extra_points_made?: number;
  extra_points_attempted?: number;
  punting_yards?: number;
  punt_returns?: number;
  kickoff_returns?: number;
  fumbles?: number;
  fumbles_lost?: number;
}

export interface TennisPlayerData {
  players: Player[];
  teams: Team[];
  yearly_records: YearlyRecord[];
  daily_records: DailyRecord[];
}

export interface TennisStats {
  matches_played?: number;
  matches_won?: number;
  matches_lost?: number;
  win_percentage?: number;
  sets_won?: number;
  sets_lost?: number;
  games_won?: number;
  games_lost?: number;
  aces?: number;
  double_faults?: number;
  first_serve_percentage?: number;
  first_serve_points_won?: number;
  second_serve_points_won?: number;
  break_points_converted?: number;
  break_points_faced?: number;
  break_point_conversion_rate?: number;
  service_games_won?: number;
  return_games_won?: number;
  tiebreaks_won?: number;
  tiebreaks_lost?: number;
  titles?: number;
  finals_reached?: number;
  ranking_points?: number;
  atp_ranking?: number;
  wta_ranking?: number;
}
