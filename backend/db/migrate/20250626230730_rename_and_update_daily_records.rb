class RenameAndUpdateDailyRecords < ActiveRecord::Migration[8.0]
  def change
    # 既存のテーブルを削除して再作成
    drop_table :daily_records if table_exists?(:daily_records)
    
    create_table :daily_records do |t|
      t.references :player, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.references :sport, null: false, foreign_key: true
      t.date :game_date, null: false
      t.jsonb :stats, null: false, default: {}
      t.text :notes

      t.timestamps
    end

    add_index :daily_records, [:player_id, :team_id, :sport_id, :game_date], unique: true, name: 'index_daily_records_on_player_team_sport_date'
    add_index :daily_records, :game_date
    add_index :daily_records, :stats, using: :gin
  end
end 