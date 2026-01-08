class AddPieceToMoveRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :move_records, :piece, :string
  end
end
