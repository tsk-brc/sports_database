class CreatePlayerTeams < ActiveRecord::Migration[8.0]
  def change
    create_table :player_teams do |t|
      t.references :player, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.date :start_date, null: false
      t.date :end_date

      t.timestamps
    end

    add_index :player_teams, [:player_id, :team_id, :start_date], unique: true
    add_index :player_teams, :start_date
    add_index :player_teams, :end_date
  end
end
