class OptimizeTennisData < ActiveRecord::Migration[8.0]
  def up
    # より具体的なインデックスを追加（既存のインデックスをチェック）

    # YearlyRecordのインデックス（既存チェック）
    unless index_exists?(:yearly_records, [ :sport_id, :year, :player_id ], name: 'index_yearly_records_on_sport_year_player')
      add_index :yearly_records, [ :sport_id, :year, :player_id ],
                name: 'index_yearly_records_on_sport_year_player'
    end

    # DailyRecordのインデックス（既存チェック）
    unless index_exists?(:daily_records, [ :sport_id, :game_date, :player_id ], name: 'index_daily_records_on_sport_date_player')
      add_index :daily_records, [ :sport_id, :game_date, :player_id ],
                name: 'index_daily_records_on_sport_date_player'
    end

    # Playerのインデックス（既存チェック）
    unless index_exists?(:players, [ :sport_id, :name ], name: 'index_players_on_sport_name_tennis')
      add_index :players, [ :sport_id, :name ],
                name: 'index_players_on_sport_name_tennis'
    end

    # PlayerTeamのインデックス（既存チェック）
    unless index_exists?(:player_teams, [ :player_id, :end_date, :start_date ], name: 'index_player_teams_on_player_dates_tennis')
      add_index :player_teams, [ :player_id, :end_date, :start_date ],
                name: 'index_player_teams_on_player_dates_tennis'
    end
  end

  def down
    # インデックスを削除（存在チェック付き）
    remove_index :yearly_records, name: 'index_yearly_records_on_sport_year_player' if index_exists?(:yearly_records, name: 'index_yearly_records_on_sport_year_player')

    remove_index :daily_records, name: 'index_daily_records_on_sport_date_player' if index_exists?(:daily_records, name: 'index_daily_records_on_sport_date_player')

    remove_index :players, name: 'index_players_on_sport_name_tennis' if index_exists?(:players, name: 'index_players_on_sport_name_tennis')

    remove_index :player_teams, name: 'index_player_teams_on_player_dates_tennis' if index_exists?(:player_teams, name: 'index_player_teams_on_player_dates_tennis')
  end
end
