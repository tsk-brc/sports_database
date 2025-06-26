class CreateYearlyRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :yearly_records do |t|
      t.references :player, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.integer :year, null: false
      t.integer :games_played
      t.integer :at_bats
      t.integer :hits
      t.integer :home_runs
      t.integer :rbis
      t.integer :runs
      t.integer :stolen_bases
      t.decimal :batting_average, precision: 4, scale: 3

      t.timestamps
    end

    add_index :yearly_records, [:player_id, :team_id, :year], unique: true
    add_index :yearly_records, :year
  end
end
