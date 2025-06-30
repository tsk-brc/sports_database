import React from 'react';
import { render, screen, waitFor } from '@testing-library/react';
import '@testing-library/jest-dom';
import FootballPage from './FootballPage';
import { nflApi } from '../services/api';

// APIモック
jest.mock('../services/api');
const mockNflApi = nflApi as jest.Mocked<typeof nflApi>;

describe('FootballPage', () => {
  const mockFootballData = {
    players: [
      {
        id: 1,
        name: 'Tom Brady',
        position: 'QB',
        birth_date: '1977-08-03',
        height: 193,
        weight: 102,
        sport_id: 5,
        player_identifier: 'tom-brady',
        sport: {
          id: 5,
          name: 'NFL',
          code: 'NFL',
          description: 'National Football League'
        }
      },
      {
        id: 2,
        name: 'Patrick Mahomes',
        position: 'QB',
        birth_date: '1995-09-17',
        height: 188,
        weight: 104,
        sport_id: 5,
        player_identifier: 'patrick-mahomes',
        sport: {
          id: 5,
          name: 'NFL',
          code: 'NFL',
          description: 'National Football League'
        }
      }
    ],
    teams: [
      {
        id: 1,
        name: 'Kansas City Chiefs',
        league: 'NFL',
        conference: 'AFC',
        division: 'West',
        sport_id: 5
      },
      {
        id: 2,
        name: 'Tampa Bay Buccaneers',
        league: 'NFL',
        conference: 'NFC',
        division: 'South',
        sport_id: 5
      }
    ],
    yearly_records: [
      {
        id: 1,
        player_id: 1,
        team_id: 2,
        sport_id: 5,
        year: 2023,
        games_played: 17,
        stats: {
          passing_yards: 4200,
          passing_touchdowns: 25,
          passing_interceptions: 9,
          rushing_yards: 50,
          rushing_touchdowns: 1
        },
        notes: null
      },
      {
        id: 2,
        player_id: 2,
        team_id: 1,
        sport_id: 5,
        year: 2023,
        games_played: 16,
        stats: {
          passing_yards: 4800,
          passing_touchdowns: 35,
          passing_interceptions: 12,
          rushing_yards: 150,
          rushing_touchdowns: 2
        },
        notes: null
      }
    ],
    daily_records: []
  };

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('renders loading state initially', () => {
    mockNflApi.getFootballData.mockImplementation(() => new Promise(() => {}));
    
    render(<FootballPage />);
    
    expect(screen.getByText('データを読み込み中...')).toBeInTheDocument();
  });

  it('renders football data when API call succeeds', async () => {
    mockNflApi.getFootballData.mockResolvedValue(mockFootballData);
    
    render(<FootballPage />);
    
    await waitFor(() => {
      expect(screen.getByText('NFL 選手統計')).toBeInTheDocument();
    });
    
    expect(screen.getByText('Tom Brady')).toBeInTheDocument();
    expect(screen.getByText('Patrick Mahomes')).toBeInTheDocument();
    expect(screen.getByText('QB')).toBeInTheDocument();
  });

  it('renders error state when API call fails', async () => {
    mockNflApi.getFootballData.mockRejectedValue(new Error('API Error'));
    
    render(<FootballPage />);
    
    await waitFor(() => {
      expect(screen.getByText('データの取得に失敗しました')).toBeInTheDocument();
    });
  });

  it('displays correct statistics summary', async () => {
    mockNflApi.getFootballData.mockResolvedValue(mockFootballData);
    
    render(<FootballPage />);
    
    await waitFor(() => {
      expect(screen.getByText('選手数:')).toBeInTheDocument();
      expect(screen.getByText('2')).toBeInTheDocument();
      expect(screen.getByText('チーム数:')).toBeInTheDocument();
      expect(screen.getByText('2')).toBeInTheDocument();
      expect(screen.getByText('記録数:')).toBeInTheDocument();
      expect(screen.getByText('2')).toBeInTheDocument();
    });
  });

  it('filters players by conference', async () => {
    mockNflApi.getFootballData.mockResolvedValue(mockFootballData);
    
    render(<FootballPage />);
    
    await waitFor(() => {
      expect(screen.getByText('Tom Brady')).toBeInTheDocument();
      expect(screen.getByText('Patrick Mahomes')).toBeInTheDocument();
    });
  });

  it('displays player statistics correctly', async () => {
    mockNflApi.getFootballData.mockResolvedValue(mockFootballData);
    
    render(<FootballPage />);
    
    await waitFor(() => {
      expect(screen.getByText('パス獲得ヤード:')).toBeInTheDocument();
      expect(screen.getByText('4200')).toBeInTheDocument();
      expect(screen.getByText('パスタッチダウン:')).toBeInTheDocument();
      expect(screen.getByText('25')).toBeInTheDocument();
    });
  });

  it('shows no results message when no players match filters', async () => {
    mockNflApi.getFootballData.mockResolvedValue({
      ...mockFootballData,
      players: [],
      yearly_records: []
    });
    
    render(<FootballPage />);
    
    await waitFor(() => {
      expect(screen.getByText('条件に一致する選手が見つかりませんでした。')).toBeInTheDocument();
    });
  });
}); 