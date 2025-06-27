class AddUniqueIndexToPlayersName < ActiveRecord::Migration[8.0]
  def change
    add_index :players, [:name, :sport_id, :player_identifier], unique: true
  end
end
