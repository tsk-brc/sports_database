class AddIndexesForTennisPerformance < ActiveRecord::Migration[7.1]
  def change
    # テニス関連のクエリパフォーマンス向上のためのインデックス

    # 年次記録の選手・年別検索を高速化（既存のsport_id_and_yearは存在するため除外）
    add_index :yearly_records, [ :player_id, :year ], name: 'index_yearly_records_on_player_id_and_year'

    # 日次記録の選手・日付別検索を高速化（既存のsport_id_and_game_dateは存在するため除外）
    add_index :daily_records, [ :player_id, :game_date ], name: 'index_daily_records_on_player_id_and_game_date'

    # PlayerTeamの現在のチーム検索を高速化
    add_index :player_teams, [ :player_id, :end_date ], name: 'index_player_teams_on_player_id_and_end_date'
    add_index :player_teams, [ :player_id, :start_date, :end_date ], name: 'index_player_teams_on_player_id_and_dates'

    # チームのスポート・リーグ・カンファレンス・名前別検索を高速化
    add_index :teams, [ :sport_id, :league, :conference, :name ], name: 'index_teams_on_sport_id_and_league_and_conference_and_name'
  end
end
