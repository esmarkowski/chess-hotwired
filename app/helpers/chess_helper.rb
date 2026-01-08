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
      "--fa-primary-color: #666; --fa-secondary-color: #000; --fa-primary-opacity: 1; --fa-secondary-opacity: 1;"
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

  def square_check_class(game, sq, piece, position)
    return "" unless game.status == "check"
    king_to_find = position.side_to_move == :white ? "K" : "k"
    piece&.to_s == king_to_find ? " square--check" : ""
  end

  def square_z_index(sq, viewer_side)
    rank = sq[1].to_i
    viewer_side == "white" ? (9 - rank) : rank
  end

  def piece_animation_class(animate)
    animate ? "fa-bounce" : ""
  end

  def piece_animation_style(animate)
    animate ? "--fa-animation-iteration-count: 1;" : ""
  end

  def captured_piece_stack(fen)
    return "".html_safe if fen.blank?

    fa_piece_classes = PIECE_FA_CLASSES[fen]
    return "".html_safe unless fa_piece_classes

    white = fen == fen.upcase
    # Styling for the piece icon
    piece_styling = unless white
      "--fa-primary-color: #666; --fa-secondary-color: #000; --fa-primary-opacity: 1; --fa-secondary-opacity: 1;"
    else
      "--fa-primary-color: #000000; --fa-secondary-color: #f8f8f8; --fa-primary-opacity: 0.6; --fa-secondary-opacity: 1;"
    end
    color_class = white ? "piece--white" : "piece--black"

    # Build the Font Awesome stack
    <<~HTML.html_safe
      <span class="fa-stack" style="font-size: 0.75em;">
        <i class="#{PIECE_PREFIX} #{fa_piece_classes} #{color_class} fa-stack-1x" style="#{piece_styling}"></i>
        <i class="fa-solid fa-ban fa-stack-2x" style="color: Tomato;"></i>
      </span>
    HTML
  end
end
