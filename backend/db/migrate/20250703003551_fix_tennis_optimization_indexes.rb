class FixTennisOptimizationIndexes < ActiveRecord::Migration[8.0]
  def up
    # Add missing indexes from the original tennis optimization migration
    # Only add indexes that don't already exist and don't conflict with removed ones

    # YearlyRecord index - check if it exists first
    unless index_exists?(:yearly_records, [ :sport_id, :year, :player_id ], name: 'index_yearly_records_on_sport_year_player')
      add_index :yearly_records, [ :sport_id, :year, :player_id ],
                name: 'index_yearly_records_on_sport_year_player'
    end

    # DailyRecord index - check if it exists first
    unless index_exists?(:daily_records, [ :sport_id, :game_date, :player_id ], name: 'index_daily_records_on_sport_date_player')
      add_index :daily_records, [ :sport_id, :game_date, :player_id ],
                name: 'index_daily_records_on_sport_date_player'
    end

    # PlayerTeam index - check if it exists first
    unless index_exists?(:player_teams, [ :player_id, :end_date, :start_date ], name: 'index_player_teams_on_player_dates_tennis')
      add_index :player_teams, [ :player_id, :end_date, :start_date ],
                name: 'index_player_teams_on_player_dates_tennis'
    end

    # Note: We do NOT add the players index 'index_players_on_sport_name_tennis'
    # because it was intentionally removed by the later migration to avoid conflicts
    # with the existing unique index 'index_players_on_sport_id_and_name'
  end

  def down
    # Remove the indexes we added (with existence checks)
    remove_index :yearly_records, name: 'index_yearly_records_on_sport_year_player' if index_exists?(:yearly_records, name: 'index_yearly_records_on_sport_year_player')

    remove_index :daily_records, name: 'index_daily_records_on_sport_date_player' if index_exists?(:daily_records, name: 'index_daily_records_on_sport_date_player')

    remove_index :player_teams, name: 'index_player_teams_on_player_dates_tennis' if index_exists?(:player_teams, name: 'index_player_teams_on_player_dates_tennis')
  end
end
