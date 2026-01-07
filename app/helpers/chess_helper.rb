module ChessHelper
  PIECE_UNICODE = {
    "K" => "♔",
    "Q" => "♕",
    "R" => "♖",
    "B" => "♗",
    "N" => "♘",
    "P" => "♙",
    "k" => "♚",
    "q" => "♛",
    "r" => "♜",
    "b" => "♝",
    "n" => "♞",
    "p" => "♟"
  }.freeze

  def chess_piece_char(piece)
    return "" if piece.nil?

    PIECE_UNICODE.fetch(piece.fen, piece.fen)
  end

  def chess_square_color(file_index, rank_index)
    (file_index + rank_index).even? ? "light" : "dark"
  end

  def game_status_label(game)
    case game.status
    when "check" then "Check"
    when "checkmate" then "Checkmate"
    when "stalemate" then "Stalemate"
    else "In play"
    end
  end
end
