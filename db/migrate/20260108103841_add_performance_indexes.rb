class AddPerformanceIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :games, :status unless index_exists?(:games, :status)
    add_index :games, [ :white_user_id, :status ] unless index_exists?(:games, [ :white_user_id, :status ])
    add_index :games, [ :black_user_id, :status ] unless index_exists?(:games, [ :black_user_id, :status ])
    add_index :move_records, [ :game_id, :ply ] unless index_exists?(:move_records, [ :game_id, :ply ])
  end
end
