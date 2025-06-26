class AddSportToPlayers < ActiveRecord::Migration[8.0]
  def change
    add_reference :players, :sport, null: false, foreign_key: true, default: 1
    add_index :players, [:sport_id, :name], unique: true
  end
end 