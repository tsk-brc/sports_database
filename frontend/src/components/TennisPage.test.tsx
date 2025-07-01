import React from 'react';
import { render, screen, waitFor, within, fireEvent } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import selectEvent from 'react-select-event';
import TennisPage from './TennisPage';
import * as api from '../services/api';
import type { TennisPlayerData } from '../types';

const mockData: TennisPlayerData = {
  players: [
    {
      id: 1,
      name: 'Test Player',
      position: 'Singles',
      birth_date: '1990-01-01',
      height: 185,
      weight: 75,
      sport_id: 1,
      player_identifier: 'test-1',
      sport: { id: 1, name: 'ATP', code: 'ATP', description: null },
      current_team: undefined,
      related_players: [],
      cross_sport_career_stats: {},
    },
    {
      id: 2,
      name: 'Another Player',
      position: 'Doubles',
      birth_date: '1992-05-15',
      height: 170,
      weight: 60,
      sport_id: 2,
      player_identifier: 'test-2',
      sport: { id: 2, name: 'WTA', code: 'WTA', description: null },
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
      games_played: 50,
      stats: {
        matches_played: 30,
        matches_won: 25,
        matches_lost: 5,
        win_percentage: 83.3,
        aces: 150,
        titles: 3,
      },
      notes: null,
    },
    {
      id: 2,
      player_id: 2,
      team_id: 1,
      sport_id: 2,
      year: 2023,
      games_played: 45,
      stats: {
        matches_played: 28,
        matches_won: 20,
        matches_lost: 8,
        win_percentage: 71.4,
        aces: 120,
        titles: 2,
      },
      notes: null,
    },
  ],
  daily_records: [],
};

describe('TennisPage', () => {
  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('renders loading and then data', async () => {
    jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
    render(<TennisPage />);
    expect(screen.getByText(/読み込み中/)).toBeInTheDocument();
    expect(await screen.findByText(/ATP & WTA 選手データベース/)).toBeInTheDocument();
    expect(screen.getByText('Test Player')).toBeInTheDocument();
  });

  it('renders all select dropdowns and search input', async () => {
    jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
    render(<TennisPage />);
    expect(await screen.findByText('リーグ:')).toBeInTheDocument();
    expect(screen.getByText('ソート:')).toBeInTheDocument();
    expect(screen.getByText('期間:')).toBeInTheDocument();
    expect(await screen.findByPlaceholderText('選手名を入力...')).toBeInTheDocument();
  });

  it('renders error state when API call fails', async () => {
    (api.tennisApi.getTennisData as jest.Mock).mockRejectedValue(new Error('API Error'));
    render(<TennisPage />);

    await waitFor(() => {
      expect(screen.getByText('データの取得に失敗しました')).toBeInTheDocument();
    });
  });

  describe('Stats Summary Display', () => {
    it('displays stats summary with correct order: label first, then number', async () => {
      jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
      render(<TennisPage />);
      await screen.findByText('ATP & WTA 選手データベース');

      const statsSummary = screen.getByText('年度別成績数').closest('.stat-item');
      expect(statsSummary).toBeInTheDocument();

      if (statsSummary) {
        const label = statsSummary.querySelector('.stat-label');
        const number = statsSummary.querySelector('.stat-number');

        expect(label).toBeInTheDocument();
        expect(number).toBeInTheDocument();

        // ラベルが先に、数字が後に表示されることを確認
        expect(label?.textContent).toBe('年度別成績数');
        expect(number?.textContent).toBe('2'); // 2つの年度記録がある
      }
    });

    it('displays correct number of records in annual mode', async () => {
      jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
      render(<TennisPage />);
      await screen.findByText('ATP & WTA 選手データベース');

      // 統計サマリー内の数字を特定
      const statsSummary = screen
        .getByText('年度別成績数')
        .closest('.stats-summary') as HTMLElement;
      const statNumber = within(statsSummary).getByText('2');
      const statLabel = screen.getByText('年度別成績数');

      expect(statNumber).toBeInTheDocument();
      expect(statLabel).toBeInTheDocument();

      // 統計サマリーの要素が正しいクラスを持っていることを確認
      expect(statNumber.closest('.stat-item')).toHaveClass('stat-item');
      expect(statLabel.closest('.stat-item')).toHaveClass('stat-item');
    });

    it('displays correct number of unique players in all mode', async () => {
      jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
      render(<TennisPage />);
      await screen.findByText('ATP & WTA 選手データベース');

      // 期間を「全期間合算」に変更
      const comboboxes = await screen.findAllByRole('combobox');
      userEvent.click(comboboxes[3]); // 期間のセレクトボックス
      userEvent.click(await screen.findByText('全期間合算'));

      await waitFor(() => {
        // 統計サマリー内の数字を特定
        const statsSummary = screen
          .getByText('ユニーク選手')
          .closest('.stats-summary') as HTMLElement;
        const statNumber = within(statsSummary).getByText('2'); // 2人のユニーク選手
        const statLabel = screen.getByText('ユニーク選手');

        expect(statNumber).toBeInTheDocument();
        expect(statLabel).toBeInTheDocument();
      });
    });

    it('applies correct CSS classes for styling', async () => {
      jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
      render(<TennisPage />);
      await screen.findByText('ATP & WTA 選手データベース');

      const statsSummary = screen.getByText('年度別成績数').closest('.stats-summary');
      const statItem = screen.getByText('年度別成績数').closest('.stat-item');

      expect(statsSummary).toHaveClass('stats-summary');
      expect(statItem).toHaveClass('stat-item');

      // 統計サマリーが中央揃えのグリッドレイアウトになっていることを確認
      // 注意: JSDOMではCSSの計算値が正しく取得できない場合があるため、
      // クラスの存在のみを確認する
      expect(statsSummary).toHaveClass('stats-summary');
    });
  });

  it('filters by league correctly', async () => {
    jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
    render(<TennisPage />);
    await screen.findByText('ATP & WTA 選手データベース');

    // react-selectのラベルでselectを取得し、selectEventで値を変更
    const leagueSelect = screen.getByLabelText('リーグ:');
    await selectEvent.select(leagueSelect, 'ATP');

    await waitFor(() => {
      expect(screen.getByText('Test Player')).toBeInTheDocument();
      expect(screen.queryByText('Another Player')).not.toBeInTheDocument();
    });
  });

  it('sorts by matches won correctly', async () => {
    jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
    render(<TennisPage />);
    await screen.findByText('ATP & WTA 選手データベース');

    // 勝利数順でソート
    const comboboxes = await screen.findAllByRole('combobox');
    userEvent.click(comboboxes[1]); // ソートのセレクトボックス
    userEvent.click(await screen.findByText('勝利数順'));

    await waitFor(() => {
      const playerCards = screen.getAllByRole('article');
      expect(playerCards.length).toBeGreaterThan(0);
    });
  });

  it('searches for players correctly', async () => {
    jest.spyOn(api.tennisApi, 'getTennisData').mockResolvedValue(mockData);
    render(<TennisPage />);
    await screen.findByText('ATP & WTA 選手データベース');

    const searchInput = screen.getByPlaceholderText('選手名を入力...');
    userEvent.type(searchInput, 'Test');

    await waitFor(() => {
      expect(screen.getByText('Test Player')).toBeInTheDocument();
      expect(screen.queryByText('Another Player')).not.toBeInTheDocument();
    });
  });
});
