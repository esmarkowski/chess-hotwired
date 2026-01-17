class CreateForkRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :fork_requests do |t|
      t.references :source_game, null: false, foreign_key: { to_table: :games }
      t.references :source_move_record, null: false, foreign_key: { to_table: :move_records }

      t.references :requester, null: false, foreign_key: { to_table: :users }
      t.references :opponent, null: false, foreign_key: { to_table: :users }

      t.text :source_fen

      t.string :status, null: false, default: "pending"

      t.references :forked_game, null: true, foreign_key: { to_table: :games }

      t.timestamps
    end

    add_index :fork_requests,
              %i[source_game_id source_move_record_id requester_id opponent_id status],
              unique: true,
              name: "index_fork_requests_on_source_and_players_and_status"

    add_index :fork_requests, :status
  end
end
