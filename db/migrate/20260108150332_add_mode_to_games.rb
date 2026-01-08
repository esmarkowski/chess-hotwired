class AddModeToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :mode, :string, default: "multiplayer", null: false
    add_index :games, :mode

    # Backfill existing games
    reversible do |dir|
      dir.up do
        # Set mode based on whether white_user_id == black_user_id
        execute <<-SQL
          UPDATE games#{' '}
          SET mode = CASE#{' '}
            WHEN white_user_id = black_user_id THEN 'solo'
            ELSE 'multiplayer'
          END
        SQL
      end
    end
  end
end
