class CreatePlayers < ActiveRecord::Migration[8.0]
  def change
    create_table :players do |t|
      t.string :name, null: false
      t.string :position, null: false
      t.date :birth_date, null: false
      t.integer :height
      t.integer :weight

      t.timestamps
    end

    add_index :players, :name
    add_index :players, :position
  end
end
