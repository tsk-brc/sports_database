class RemoveDuplicatePlayersIndex < ActiveRecord::Migration[8.0]
  def up
    # Remove the duplicate index that was created by the tennis optimization migration
    # The original unique index 'index_players_on_sport_id_and_name' should remain
    remove_index :players, name: 'index_players_on_sport_name_tennis'
  end

  def down
    # Re-add the duplicate index if we need to rollback
    add_index :players, [ :sport_id, :name ], name: 'index_players_on_sport_name_tennis'
  end
end
