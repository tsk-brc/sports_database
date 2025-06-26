class AddSportToTeams < ActiveRecord::Migration[8.0]
  def change
    add_reference :teams, :sport, null: false, foreign_key: true, default: 1
    add_index :teams, [:sport_id, :name], unique: true
  end
end 