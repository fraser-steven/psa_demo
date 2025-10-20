class AddStatsToPlayers < ActiveRecord::Migration[7.0]
  def change
    add_column :players, :win_rate, :integer
    add_column :players, :recent_form, :string
  end
end
