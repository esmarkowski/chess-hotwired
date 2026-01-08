module ChessHelper
  PIECE_PREFIX = "fa-duotone fa-thin"
  PIECE_FA_CLASSES = {
    "K" => "fa-chess-king",
    "Q" => "fa-chess-queen",
    "R" => "fa-chess-rook",
    "B" => "fa-chess-bishop",
    "N" => "fa-chess-knight",
    "P" => "fa-chess-pawn",
    "k" => "fa-chess-king",
    "q" => "fa-chess-queen",
    "r" => "fa-chess-rook",
    "b" => "fa-chess-bishop",
    "n" => "fa-chess-knight",
    "p" => "fa-chess-pawn"
  }.freeze

  def chess_piece_char(piece)
    return "".html_safe if piece.nil?

    fen = piece.fen
    chess_piece_from_fen(fen)
  end

  def chess_piece_from_fen(fen)
    return "".html_safe if fen.blank?

    fa_classes = PIECE_FA_CLASSES[fen]
    return "".html_safe unless fa_classes

    white = fen == fen.upcase
    # White pieces are uppercase, black pieces are lowercase
    styling = unless white
      "--fa-primary-color: #999999; --fa-secondary-color: #000; --fa-primary-opacity: 1; --fa-secondary-opacity: 1;"
    else
      "--fa-primary-color: #000000; --fa-secondary-color: #f8f8f8; --fa-primary-opacity: 0.6; --fa-secondary-opacity: 1;"
    end
    color_class = white ? "piece--white" : "piece--black"

    "<i class=\"#{PIECE_PREFIX} #{fa_classes} #{color_class}\" style=\"#{styling}\"></i>".html_safe
  end

  def chess_square_color(file, rank)
    # Calculate based on actual chess coordinates, not visual indices
    # Files: a=0, b=1, c=2, ... h=7
    # Ranks: 1-8
    # A square is light if (file_num + rank) is even
    file_num = file.is_a?(String) ? (file.ord - "a".ord) : file
    rank_num = rank.is_a?(String) ? rank.to_i : rank
    (file_num + rank_num).even? ? "light" : "dark"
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
