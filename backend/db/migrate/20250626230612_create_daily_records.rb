class CreateDailyRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :daily_records do |t|
      t.references :player, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.date :game_date, null: false
      t.integer :at_bats
      t.integer :hits
      t.integer :home_runs
      t.integer :rbis
      t.integer :runs
      t.integer :stolen_bases

      t.timestamps
    end

    add_index :daily_records, [:player_id, :team_id, :game_date], unique: true
    add_index :daily_records, :game_date
  end
end
