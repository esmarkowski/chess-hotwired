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

  def chess_piece_from_fen(fen, classes: [])
    return "".html_safe if fen.blank?

    piece = PIECE_FA_CLASSES[fen]

    # uppercase are white pieces
    side = fen == fen.dup.upcase ? :white : :black

    piece_icon(piece, side: side, classes: classes)
  end

  def piece_icon(piece, side: :white, classes: [], style: nil)
    white = side.to_sym == :white
    style = if white
      "--fa-primary-color: #000000; --fa-secondary-color: #f8f8f8; --fa-primary-opacity: 0.6; --fa-secondary-opacity: 1;"
    else
      "--fa-primary-color: #666; --fa-secondary-color: #000; --fa-primary-opacity: 1; --fa-secondary-opacity: 1;"
    end

    piece_color = white ? "piece--white" : "piece--black"
    piece_classes = [ PIECE_PREFIX, piece, piece_color ]
    tag.i(class: (piece_classes + classes).flatten.uniq.join(" "), style: style).html_safe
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
    return "" unless game.check?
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
    animate ? "--fa-animation-iteration-count: 2; --fa-animation-duration: 0.4s;" : ""
  end

  def is_visual_left_edge?(file, viewer_side)
    viewer_side == "black" ? file == "h" : file == "a"
  end

  def is_visual_bottom_edge?(rank, viewer_side)
    viewer_side == "black" ? rank.to_s == "8" : rank.to_s == "1"
  end

  def captured_piece_stack(fen)
    piece = chess_piece_from_fen(fen, classes: [ "fa-stack-1x" ])
    # Build the Font Awesome stack
    content = capture do
      concat(piece)
      concat(tag.i(class: "fa-solid fa-ban fa-stack-2x", style: "color: Tomato; opacity: 0.8;"))
    end
    tag.span(content, class: "fa-stack", style: "font-size: 0.75em;").html_safe
  end

  def chess_viewer_side(viewer_side)
    side = viewer_side.to_s
    return side if side == "white" || side == "black"

    "white"
  end

  def chess_board_files(viewer_side)
    files = ("a".."h").to_a
    chess_viewer_side(viewer_side) == "black" ? files.reverse : files
  end

  def chess_board_ranks(viewer_side)
    chess_viewer_side(viewer_side) == "black" ? (1..8).to_a : 8.downto(1).to_a
  end

  def chess_last_move_to(last_move_uci)
    return nil if last_move_uci.blank? || last_move_uci.length < 4

    last_move_uci[-2..-1]
  end

  def chess_board_container_class(coordinates_enabled:)
    coordinates_enabled ? "board--show-coordinates" : nil
  end

  def chess_board_data_attrs(game:, viewer_side:)
    {
      controller: "board",
      board_game_share_hash_value: game.share_hash,
      viewer_side: chess_viewer_side(viewer_side)
    }
  end
end
