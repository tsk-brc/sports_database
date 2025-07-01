class Api::TennisController < ApplicationController
  def index
    # ATPとWTAのスポーツを取得
    atp = Sport.find_by(code: 'ATP')
    wta = Sport.find_by(code: 'WTA')

    # 選手データを取得（関連する選手情報も含める）
    players = Player.joins(:sport)
                   .where(sports: { code: [ 'ATP', 'WTA' ] })
                   .includes(:sport)
                   .order(:name)

    # チームデータを取得
    teams = Team.joins(:sport)
                .where(sports: { code: [ 'ATP', 'WTA' ] })
                .order(:league, :conference, :name)

    # 年次記録を取得
    yearly_records = YearlyRecord.joins(:sport)
                                .where(sports: { code: [ 'ATP', 'WTA' ] })
                                .includes(:player, :team)
                                .order(year: :desc)

    # 日次記録を取得
    daily_records = DailyRecord.joins(:sport)
                              .where(sports: { code: [ 'ATP', 'WTA' ] })
                              .includes(:player, :team)
                              .order(game_date: :desc)
                              .limit(100) # 最新100件に制限

    # 選手データに現在のチーム情報を追加
    players_with_teams = players.map do |player|
      player_data = player.as_json(include: [ :sport ])
      player_data['current_team'] = player.current_team&.as_json
      player_data['related_players'] = player.related_players.as_json(include: [ :sport ])
      player_data['cross_sport_career_stats'] = player.cross_sport_career_stats
      player_data
    end

    render json: {
      players: players_with_teams,
      teams: teams.as_json,
      yearly_records: yearly_records.as_json(include: [ :player, :team ]),
      daily_records: daily_records.as_json(include: [ :player, :team ]),
    }
  end
end
