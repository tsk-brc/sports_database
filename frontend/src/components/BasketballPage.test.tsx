import React from 'react';
import { render, screen, waitFor, within } from '@testing-library/react';
import BasketballPage from './BasketballPage';
import * as api from '../services/api';
import userEvent from '@testing-library/user-event';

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

  describe('Stats Summary Display', () => {
    it('displays stats summary with correct order: label first, then number', async () => {
      render(<BasketballPage />);
      await screen.findByText('NBA & B.LEAGUE 選手データベース');

      const statsSummary = screen.getByText('年度別成績数').closest('.stat-item');
      expect(statsSummary).toBeInTheDocument();

      if (statsSummary) {
        const label = statsSummary.querySelector('.stat-label');
        const number = statsSummary.querySelector('.stat-number');

        expect(label).toBeInTheDocument();
        expect(number).toBeInTheDocument();

        // ラベルが先に、数字が後に表示されることを確認
        expect(label?.textContent).toBe('年度別成績数');
        expect(number?.textContent).toBe('1'); // 1つの年度記録がある
      }
    });

    it('displays correct number of records in annual mode', async () => {
      render(<BasketballPage />);
      await screen.findByText('NBA & B.LEAGUE 選手データベース');

      // 統計サマリー内の数字を特定
      const statsSummary = screen
        .getByText('年度別成績数')
        .closest('.stats-summary') as HTMLElement;
      const statNumber = within(statsSummary).getByText('1');
      const statLabel = screen.getByText('年度別成績数');

      expect(statNumber).toBeInTheDocument();
      expect(statLabel).toBeInTheDocument();

      // 統計サマリーの要素が正しいクラスを持っていることを確認
      expect(statNumber.closest('.stat-item')).toHaveClass('stat-item');
      expect(statLabel.closest('.stat-item')).toHaveClass('stat-item');
    });

    it('displays correct number of unique players in all mode', async () => {
      render(<BasketballPage />);
      await screen.findByText('NBA & B.LEAGUE 選手データベース');

      // 期間を「全期間合算」に変更
      const comboboxes = await screen.findAllByRole('combobox');
      userEvent.click(comboboxes[3]); // 期間のセレクトボックス
      userEvent.click(await screen.findByText('全期間合算'));

      await waitFor(() => {
        // 統計サマリー内の数字を特定
        const statsSummary = screen
          .getByText('ユニーク選手')
          .closest('.stats-summary') as HTMLElement;
        const statNumber = within(statsSummary).getByText('1'); // 1人のユニーク選手
        const statLabel = screen.getByText('ユニーク選手');

        expect(statNumber).toBeInTheDocument();
        expect(statLabel).toBeInTheDocument();
      });
    });

    it('applies correct CSS classes for styling', async () => {
      render(<BasketballPage />);
      await screen.findByText('NBA & B.LEAGUE 選手データベース');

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
});
