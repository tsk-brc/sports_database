import React from 'react';
import { render, screen, waitFor, fireEvent, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import BaseballPage from './BaseballPage';
import * as api from '../services/api';

// Minimal mock data for all test cases
const mockData = {
  players: [
    {
      id: 1,
      name: 'Test Player',
      position: 'P/DH',
      birth_date: '1990-01-01',
      height: 180,
      weight: 80,
      sport: { code: 'MLB', name: 'MLB' },
      player_identifier: 'test_player_19900101',
      current_team: { name: 'Test Team', conference: 'Test Conf' },
      related_players: [],
    },
    {
      id: 2,
      name: 'Hitter Only',
      position: '1B',
      birth_date: '1992-02-02',
      height: 185,
      weight: 90,
      sport: { code: 'MLB', name: 'MLB' },
      player_identifier: 'hitter_19920202',
      current_team: null,
      related_players: [],
    },
    {
      id: 3,
      name: 'Pitcher Only',
      position: 'P',
      birth_date: '1993-03-03',
      height: 190,
      weight: 95,
      sport: { code: 'MLB', name: 'MLB' },
      player_identifier: 'pitcher_19930303',
      current_team: null,
      related_players: [],
    },
  ],
  teams: [],
  yearly_records: [
    // Test Player: two years, one with innings, one with at_bats only
    {
      id: 1,
      player_id: 1,
      year: 2023,
      stats: { home_runs: 10, era: 2.5, at_bats: 100, innings_pitched: 50 },
    },
    {
      id: 2,
      player_id: 1,
      year: 2022,
      stats: { home_runs: 5, era: 3.0, at_bats: 50, innings_pitched: 0 },
    },
    // Hitter Only: no innings_pitched
    {
      id: 3,
      player_id: 2,
      year: 2023,
      stats: { home_runs: 20, at_bats: 200 },
    },
    // Pitcher Only: no at_bats
    {
      id: 4,
      player_id: 3,
      year: 2023,
      stats: { era: 1.8, innings_pitched: 120 },
    },
    // Pitcher Only: at_bats = 1 (should show in home_runs sort)
    {
      id: 5,
      player_id: 3,
      year: 2022,
      stats: { home_runs: 1, at_bats: 1, era: 2.0, innings_pitched: 0 },
    },
  ],
  daily_records: [],
};

jest.spyOn(api.baseballApi, 'getBaseballData').mockResolvedValue(mockData as any);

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

  it('shows all years for a player in annual mode', async () => {
    render(<BaseballPage periodTypeProp="annual" />);
    await screen.findByText('MLB & NPB 選手データベース'); // ローディング完了待ち
    const h4s = screen.getAllByRole('heading', { level: 4 });
    expect(h4s.some((h) => h.textContent?.includes('2023年 成績'))).toBe(true);
    expect(h4s.some((h) => h.textContent?.includes('2022年 成績'))).toBe(true);
  });

  it('shows only all-period summary in all mode', async () => {
    render(<BaseballPage periodTypeProp="all" />);
    await screen.findByText('MLB & NPB 選手データベース'); // ローディング完了待ち
    await waitFor(() => {
      const h4sAll = screen.getAllByRole('heading', { level: 4 });
      expect(h4sAll.some((h) => h.textContent?.includes('全期間合算成績'))).toBe(true);
    });
  });

  it('filters out players with 0 innings when sorting by ERA (annual)', async () => {
    render(<BaseballPage periodTypeProp="annual" />);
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
    render(<BaseballPage periodTypeProp="all" />);
    await screen.findByText('MLB & NPB 選手データベース');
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
});
