import React from 'react';
import { render, screen, waitFor } from '@testing-library/react';
import BasketballPage from './BasketballPage';
import * as api from '../services/api';

const mockData = {
  players: [
    {
      id: 1,
      name: 'Test Player',
      position: 'PG',
      birth_date: '1990-01-01',
      height: 190,
      weight: 85,
      sport_id: 1,
      player_identifier: 'test-1',
      sport: { id: 1, name: 'NBA', code: 'NBA', description: null },
      current_team: undefined,
      related_players: [],
      cross_sport_career_stats: {},
    },
  ],
  teams: [],
  yearly_records: [
    {
      id: 1,
      player_id: 1,
      team_id: 1,
      sport_id: 1,
      year: 2023,
      games_played: 82,
      stats: { points_per_game: 25.3, rebounds_per_game: 7.1, assists_per_game: 8.2 },
      notes: null,
    },
  ],
  daily_records: [],
};

jest.spyOn(api.nbaApi, 'getBasketballData').mockResolvedValue(mockData);

describe('BasketballPage', () => {
  it('renders loading and then data', async () => {
    render(<BasketballPage />);
    expect(screen.getByText(/読み込み中/)).toBeInTheDocument();
    expect(await screen.findByText(/NBA & B.LEAGUE 選手データベース/)).toBeInTheDocument();
    expect(screen.getByText('Test Player')).toBeInTheDocument();
  });
});
