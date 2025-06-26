class RenameAndUpdateYearlyRecords < ActiveRecord::Migration[8.0]
  def change
    # 既存のテーブルを削除して再作成
    drop_table :yearly_records if table_exists?(:yearly_records)
    
    create_table :yearly_records do |t|
      t.references :player, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.references :sport, null: false, foreign_key: true
      t.integer :year, null: false
      t.integer :games_played
      t.jsonb :stats, null: false, default: {}
      t.text :notes

      t.timestamps
    end

    add_index :yearly_records, [:player_id, :team_id, :sport_id, :year], unique: true, name: 'index_yearly_records_on_player_team_sport_year'
    add_index :yearly_records, :year
    add_index :yearly_records, :stats, using: :gin
  end
end 