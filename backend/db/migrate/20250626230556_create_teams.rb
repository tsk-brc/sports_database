class CreateTeams < ActiveRecord::Migration[8.0]
  def change
    create_table :teams do |t|
      t.string :name, null: false
      t.string :conference, null: false
      t.string :division, null: false
      t.integer :founded_year

      t.timestamps
    end

    add_index :teams, :name
    add_index :teams, :conference
    add_index :teams, :division
  end
end
