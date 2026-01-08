class AddShareHashToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :share_hash, :string
    add_index :games, :share_hash, unique: true

    # Backfill existing games with unique share_hash values
    reversible do |dir|
      dir.up do
        Game.find_each do |game|
          loop do
            hash = SecureRandom.urlsafe_base64(8)
            unless Game.exists?(share_hash: hash)
              game.update_column(:share_hash, hash)
              break
            end
          end
        end
      end
    end
  end
end
