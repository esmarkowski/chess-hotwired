class AddMoveContextToMoveRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :move_records, :is_check, :boolean, default: false, null: false
    add_column :move_records, :is_checkmate, :boolean, default: false, null: false
    add_column :move_records, :is_stalemate, :boolean, default: false, null: false
    add_column :move_records, :castling_side, :string
    add_column :move_records, :is_en_passant, :boolean, default: false, null: false
  end
end
