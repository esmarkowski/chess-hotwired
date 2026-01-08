class AddCapturedPieceToMoveRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :move_records, :captured_piece, :string
  end
end
