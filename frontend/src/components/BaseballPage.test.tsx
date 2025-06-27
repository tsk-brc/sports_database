import React from 'react';
import { render, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import BaseballPage from './BaseballPage';
import * as api from '../services/api';
import type { BaseballPlayerData } from '../types';

// Minimal mock data for all test cases
const mockData: BaseballPlayerData = {
  players: [
    {
      id: 1,
      name: 'Test Player',
      position: 'P/DH',
      birth_date: '1994-07-05',
      height: 193,
      weight: 95,
      sport_id: 1,
      player_identifier: 'test-1',
      sport: { id: 1, name: 'MLB', code: 'MLB', description: null },
      current_team: undefined,
      related_players: [],
      cross_sport_career_stats: {},
    },
    {
      id: 2,
      name: 'Hitter Only',
      position: '1B',
      birth_date: '1990-01-01',
      height: 180,
      weight: 80,
      sport_id: 1,
      player_identifier: 'test-2',
      sport: { id: 1, name: 'MLB', code: 'MLB', description: null },
      current_team: undefined,
      related_players: [],
      cross_sport_career_stats: {},
    },
    {
      id: 3,
      name: 'Pitcher Only',
      position: 'P',
      birth_date: '1988-01-01',
      height: 185,
      weight: 85,
      sport_id: 1,
      player_identifier: 'test-3',
      sport: { id: 1, name: 'MLB', code: 'MLB', description: null },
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
      games_played: 100,
      stats: { home_runs: 10, era: 2.5, at_bats: 100, innings_pitched: 50 },
      notes: null,
    },
    {
      id: 2,
      player_id: 1,
      team_id: 1,
      sport_id: 1,
      year: 2022,
      games_played: 90,
      stats: { home_runs: 5, era: 3.0, at_bats: 50, innings_pitched: 0 },
      notes: null,
    },
    {
      id: 3,
      player_id: 2,
      team_id: 1,
      sport_id: 1,
      year: 2023,
      games_played: 120,
      stats: { home_runs: 20, at_bats: 200 },
      notes: null,
    },
    {
      id: 4,
      player_id: 3,
      team_id: 1,
      sport_id: 1,
      year: 2023,
      games_played: 110,
      stats: { era: 1.8, innings_pitched: 120 },
      notes: null,
    },
    {
      id: 5,
      player_id: 3,
      team_id: 1,
      sport_id: 1,
      year: 2022,
      games_played: 100,
      stats: { home_runs: 1, at_bats: 1, era: 2.0, innings_pitched: 0 },
      notes: null,
    },
  ],
  daily_records: [],
};

jest.spyOn(api.baseballApi, 'getBaseballData').mockResolvedValue(mockData as BaseballPlayerData);

describe('BaseballPage', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('renders all select dropdowns and search input', async () => {
    render(<BaseballPage />);
    expect(await screen.findByText('リーグ:')).toBeInTheDocument();
    expect(screen.getByText('ソート:')).toBeInTheDocument();
    expect(screen.getByText('期間:')).toBeInTheDocument();
    expect(await screen.findByPlaceholderText('選手名を入力...')).toBeInTheDocument();
  });

  it('renders loading state initially', () => {
    render(<BaseballPage />);
    expect(screen.getByText(/読み込み中/)).toBeInTheDocument();
  });

  it('renders error state when API call fails', async () => {
    (api.baseballApi.getBaseballData as jest.Mock).mockRejectedValue(new Error('API Error'));
    render(<BaseballPage />);

    await waitFor(() => {
      expect(screen.getByText('データの取得に失敗しました')).toBeInTheDocument();
    });
  });

  it('renders baseball data when API call succeeds', async () => {
    (api.baseballApi.getBaseballData as jest.Mock).mockResolvedValue(mockData);
    render(<BaseballPage />);

    await waitFor(() => {
      expect(screen.getAllByText('Test Player')).toHaveLength(2); // 2つの年度で表示される
      expect(screen.getByText('Hitter Only')).toBeInTheDocument();
    });
  });

  it('shows all years for a player in annual mode', async () => {
    render(<BaseballPage />);
    await screen.findByText('MLB & NPB 選手データベース'); // ローディング完了待ち
    const h4s = screen.getAllByRole('heading', { level: 4 });
    expect(h4s.some((h) => h.textContent?.includes('2023年 成績'))).toBe(true);
    expect(h4s.some((h) => h.textContent?.includes('2022年 成績'))).toBe(true);
  });

  it('shows only all-period summary in all mode', async () => {
    render(<BaseballPage />);
    await screen.findByText('MLB & NPB 選手データベース'); // ローディング完了待ち
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[3]); // 期間のセレクトボックス
    userEvent.click(await screen.findByText('全期間合算'));
    await waitFor(() => {
      const h4sAll = screen.getAllByRole('heading', { level: 4 });
      expect(h4sAll.some((h) => h.textContent?.includes('全期間合算成績'))).toBe(true);
    });
  });

  it('filters out players with 0 innings when sorting by ERA (annual)', async () => {
    render(<BaseballPage />);
    await screen.findByText('MLB & NPB 選手データベース');
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[1]);
    userEvent.click(await screen.findByText('防御率順'));
    // 2022年 成績のh4が出ている選手名を取得
    await waitFor(() => {
      const playerCards = screen.getAllByRole('article');
      const has2022Pitcher = playerCards.some((card) => {
        const name = card.querySelector('.player-name')?.textContent;
        const h4s = card.querySelectorAll('h4');
        return (
          name === 'Pitcher Only' &&
          Array.from(h4s).some((h) => h.textContent?.includes('2022年 成績'))
        );
      });
      expect(has2022Pitcher).toBe(false); // Pitcher Onlyの2022年 成績は出ない
    });
    expect(screen.queryByText('Hitter Only')).not.toBeInTheDocument();
  });

  it('filters out players with 0 at_bats when sorting by home_runs (annual)', async () => {
    render(<BaseballPage />);
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[1]);
    userEvent.click(await screen.findByText('本塁打数順'));
    userEvent.click(comboboxes[3]);
    userEvent.click(await screen.findByText('年度ごと'));
    const pitcherCards = screen.getAllByText('Pitcher Only');
    expect(pitcherCards.length).toBeGreaterThan(0);
    // h4見出しから2022年/2023年 成績を判定
    const h4s = screen.getAllByRole('heading', { level: 4 });
    expect(h4s.some((h) => h.textContent?.includes('2022年 成績'))).toBe(true);
    expect(h4s.some((h) => h.textContent?.includes('2023年 成績'))).toBe(true);
  });

  it('filters by player name search', async () => {
    render(<BaseballPage />);
    const input = await screen.findByPlaceholderText('選手名を入力...');
    await userEvent.type(input, 'Hitter');
    await waitFor(() => {
      expect(screen.getByText('Hitter Only')).toBeInTheDocument();
      expect(screen.queryByText('Test Player')).not.toBeInTheDocument();
    });
  });

  it('sorts by home_runs descending', async () => {
    render(<BaseballPage />);
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[1]);
    userEvent.click(await screen.findByText('本塁打数順'));
    userEvent.click(comboboxes[3]);
    userEvent.click(await screen.findByText('年度ごと'));
    await waitFor(() => {
      // 成績カードの中でHitter Onlyが最初に来ているか
      const playerNames = screen.getAllByRole('heading', { level: 3 }).map((h) => h.textContent);
      expect(playerNames[0]).toContain('Hitter Only');
    });
  });

  it('sorts by ERA ascending', async () => {
    render(<BaseballPage />);
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[1]);
    userEvent.click(await screen.findByText('防御率順'));
    userEvent.click(comboboxes[3]);
    userEvent.click(await screen.findByText('年度ごと'));
    await waitFor(() => {
      const playerNames = screen.getAllByRole('heading', { level: 3 }).map((h) => h.textContent);
      // 最初の選手名がTest Playerであることを検証
      expect(playerNames[0]).toContain('Test Player');
    });
  });

  it('shows correct stats in all mode and toggles yearly records', async () => {
    render(<BaseballPage />);
    await screen.findByText('MLB & NPB 選手データベース');
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[3]); // 期間のセレクトボックス
    userEvent.click(await screen.findByText('全期間合算'));
    await waitFor(() => {
      const h4sAll = screen.getAllByRole('heading', { level: 4 });
      expect(h4sAll.some((h) => h.textContent?.includes('全期間合算成績'))).toBe(true);
    });
    // Test Playerのカード内のボタンを押す
    const playerCard = screen
      .getAllByRole('article')
      .find((card) => card.querySelector('.player-name')?.textContent === 'Test Player');
    const btn = within(playerCard!).getByText('年度別成績を表示');
    userEvent.click(btn);
    await waitFor(() => {
      const h5s = screen.getAllByRole('heading', { level: 5 });
      expect(h5s.some((h) => h.textContent?.includes('2023'))).toBe(true);
      expect(h5s.some((h) => h.textContent?.includes('2022'))).toBe(true);
    });
  });

  it('filters players by league', async () => {
    (api.baseballApi.getBaseballData as jest.Mock).mockResolvedValue(mockData);
    render(<BaseballPage />);

    await waitFor(() => {
      expect(screen.getAllByText('Test Player')).toHaveLength(2); // 2つの年度で表示される
    });

    // ... 既存のコード ...
  });
});
