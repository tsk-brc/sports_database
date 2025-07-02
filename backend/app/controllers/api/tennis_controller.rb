class Api::TennisController < ApplicationController
  def index
    # キャッシュキーを設定（データが変更されない限りキャッシュを使用）
    cache_key = "tennis_data_#{Player.maximum(:updated_at)&.to_i}_#{YearlyRecord.maximum(:updated_at)&.to_i}_#{Team.maximum(:updated_at)&.to_i}_#{DailyRecord.maximum(:updated_at)&.to_i}"

    tennis_data = Rails.cache.fetch(cache_key, expires_in: 5.minutes) do
      # ATPとWTAのスポーツを取得
      atp = Sport.find_by(code: 'ATP')
      wta = Sport.find_by(code: 'WTA')

      # 選手データを一括取得（関連データも含める）
      players = Player.joins(:sport)
                     .where(sports: { code: [ 'ATP', 'WTA' ] })
                     .includes(:sport, :player_teams, :teams)
                     .order(:name)

      # チームデータを一括取得
      teams = Team.joins(:sport)
                  .where(sports: { code: [ 'ATP', 'WTA' ] })
                  .order(:league, :conference, :name)

      # 年次記録を一括取得（すべての年度データを取得）
      # Note: Removed 3-year limit to allow access to all historical data
      yearly_records = YearlyRecord.joins(:sport)
                                  .where(sports: { code: [ 'ATP', 'WTA' ] })
                                  .includes(:player, :team)
                                  .order(year: :desc)

      # 日次記録を一括取得（最新30件に制限）
      daily_records = DailyRecord.joins(:sport)
                                .where(sports: { code: [ 'ATP', 'WTA' ] })
                                .includes(:player, :team)
                                .order(game_date: :desc)
                                .limit(30)

      # PlayerTeamデータを一括取得（現在のチーム情報用）
      current_player_teams = PlayerTeam.includes(:team)
                                      .where('end_date IS NULL OR end_date >= ?', Time.zone.now)
                                      .order(:player_id, :start_date)

      # 選手データを効率的に処理
      players_with_teams = players.map do |player|
        player_data = player.as_json(include: [ :sport ])

        # 現在のチームを効率的に取得（メモリ内で検索）
        current_team = current_player_teams.find { |pt| pt.player_id == player.id }&.team
        player_data['current_team'] = current_team&.as_json

        # 関連選手の検索を削除（パフォーマンス向上のため）
        player_data['related_players'] = []

        # クロススポート統計を削除
        player_data['cross_sport_career_stats'] = {
          total_matches: 0,
          total_wins: 0,
          total_titles: 0,
        }

        player_data
      end

      {
        players: players_with_teams,
        teams: teams.as_json,
        yearly_records: yearly_records.as_json(include: [ :player, :team ]),
        daily_records: daily_records.as_json(include: [ :player, :team ]),
      }
    end

    render json: tennis_data
  end
end
