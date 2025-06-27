class AddPlayerIdentifierToPlayers < ActiveRecord::Migration[8.0]
  def change
    add_column :players, :player_identifier, :string
    add_index :players, :player_identifier
  end
end
