class RemoveCityFromTeams < ActiveRecord::Migration[8.0]
  def change
    remove_column :teams, :city, :string
  end
end
