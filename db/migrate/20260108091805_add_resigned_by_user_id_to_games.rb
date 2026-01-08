class AddResignedByUserIdToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :resigned_by_user_id, :integer
    add_index :games, :resigned_by_user_id
    add_foreign_key :games, :users, column: :resigned_by_user_id
  end
end
