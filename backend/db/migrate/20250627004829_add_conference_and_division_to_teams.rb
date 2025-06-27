class AddConferenceAndDivisionToTeams < ActiveRecord::Migration[8.0]
  def change
    add_column :teams, :conference, :string
    add_column :teams, :division, :string
  end
end
