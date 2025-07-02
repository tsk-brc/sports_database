class OptimizeTennisData < ActiveRecord::Migration[7.1]
  def up
    # 古いデータを削除してパフォーマンスを向上
    # 5年以上前の年次記録を削除
    YearlyRecord.joins(:sport)
                .where(sports: { code: [ 'ATP', 'WTA' ] })
                .where('year < ?', 5.years.ago.year)
                .delete_all

    # 1年以上前の日次記録を削除
    DailyRecord.joins(:sport)
               .where(sports: { code: [ 'ATP', 'WTA' ] })
               .where('game_date < ?', 1.year.ago)
               .delete_all

    # より具体的なインデックスを追加
    add_index :yearly_records, [ :sport_id, :year, :player_id ],
              name: 'index_yearly_records_on_sport_year_player'

    add_index :daily_records, [ :sport_id, :game_date, :player_id ],
              name: 'index_daily_records_on_sport_date_player'

    # 選手名での検索を高速化
    add_index :players, [ :sport_id, :name ],
              name: 'index_players_on_sport_name_tennis'

    # PlayerTeamの現在チーム検索を最適化
    add_index :player_teams, [ :player_id, :end_date, :start_date ],
              name: 'index_player_teams_on_player_dates_tennis'
  end

  def down
    remove_index :yearly_records, name: 'index_yearly_records_on_sport_year_player'
    remove_index :daily_records, name: 'index_daily_records_on_sport_date_player'
    remove_index :players, name: 'index_players_on_sport_name_tennis'
    remove_index :player_teams, name: 'index_player_teams_on_player_dates_tennis'
  end
end
