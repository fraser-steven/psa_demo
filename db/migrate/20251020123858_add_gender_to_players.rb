class AddGenderToPlayers < ActiveRecord::Migration[7.0]  # or your Rails version
  def change
    add_column :players, :gender, :string
    add_index :players, :gender
  end
end
