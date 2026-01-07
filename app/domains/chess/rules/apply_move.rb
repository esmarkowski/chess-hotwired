module Chess
  module Rules
    module ApplyMove
      module_function

      def call(position, move)
        raise ArgumentError, "expected Chess::Position" unless position.is_a?(Chess::Position)
        raise ArgumentError, "expected Chess::Move" unless move.is_a?(Chess::Move)

        from = move.from.to_s
        to = move.to.to_s

        moving_piece = position.piece_at(from)
        raise Chess::Error, "no piece at #{from}" unless moving_piece

        board = position.fen.board.dup
        captured_piece = position.piece_at(to)

        if EnPassant.en_passant_capture?(position, moving_piece, from: from, to: to)
          captured_sq = EnPassant.captured_square_for(to, side: moving_piece.color)
          board.delete(captured_sq)
        end

        new_piece_char = apply_promotion_if_needed(moving_piece, move)

        board.delete(from)
        board[to] = new_piece_char

        if Castling.castling_move?(moving_piece, from: from, to: to)
          rook_from, rook_to = Castling.rook_move_for_castle(from: from, to: to)
          board[rook_to] = board.fetch(rook_from)
          board.delete(rook_from)
        end

        next_active = position.side_to_move == :white ? :black : :white

        next_castling = update_castling_rights(
          position.castling_rights,
          moving_piece: moving_piece,
          from: from,
          captured_piece: captured_piece,
          captured_to: to
        )

        next_ep = update_en_passant_target(moving_piece, from: from, to: to)

        next_halfmove = if moving_piece.type == :pawn || captured_piece
                          0
        else
                          position.fen.halfmove_clock + 1
        end

        next_fullmove = if position.side_to_move == :black
                          position.fen.fullmove_number + 1
        else
                          position.fen.fullmove_number
        end

        fen_string = [
          serialize_placement(board),
          next_active == :white ? "w" : "b",
          next_castling.empty? ? "-" : next_castling,
          next_ep || "-",
          next_halfmove.to_s,
          next_fullmove.to_s
        ].join(" ")

        Chess::Position.from_fen(fen_string)
      end

      def apply_promotion_if_needed(moving_piece, move)
        return moving_piece.fen unless moving_piece.type == :pawn
        return moving_piece.fen if move.promotion.nil?

        to_rank = move.to.to_s[1].to_i
        last_rank = moving_piece.color == :white ? 8 : 1
        unless to_rank == last_rank
          raise Chess::Error, "promotion only allowed on last rank"
        end

        promotion = move.promotion.to_s.downcase
        unless %w[q r b n].include?(promotion)
          raise Chess::Error, "invalid promotion: #{move.promotion.inspect}"
        end

        moving_piece.color == :white ? promotion.upcase : promotion
      end

      def update_castling_rights(rights, moving_piece:, from:, captured_piece:, captured_to:)
        r = rights.dup

        if moving_piece.type == :king
          r.delete!(moving_piece.color == :white ? "KQ" : "kq")
        elsif moving_piece.type == :rook
          if from == "h1" then r.delete!("K") end
          if from == "a1" then r.delete!("Q") end
          if from == "h8" then r.delete!("k") end
          if from == "a8" then r.delete!("q") end
        end

        if captured_piece&.type == :rook
          if captured_to == "h1" then r.delete!("K") end
          if captured_to == "a1" then r.delete!("Q") end
          if captured_to == "h8" then r.delete!("k") end
          if captured_to == "a8" then r.delete!("q") end
        end

        r
      end

      def update_en_passant_target(moving_piece, from:, to:)
        return nil unless moving_piece.type == :pawn

        from_file = from[0]
        from_rank = from[1].to_i
        to_rank = to[1].to_i

        if moving_piece.color == :white && from_rank == 2 && to_rank == 4
          "#{from_file}3"
        elsif moving_piece.color == :black && from_rank == 7 && to_rank == 5
          "#{from_file}6"
        else
          nil
        end
      end

      def serialize_placement(board)
        (8).downto(1).map do |rank|
          empties = 0
          out = +""

          ("a".."h").each do |file|
            square = "#{file}#{rank}"
            piece = board[square]

            if piece
              if empties.positive?
                out << empties.to_s
                empties = 0
              end
              out << piece
            else
              empties += 1
            end
          end

          out << empties.to_s if empties.positive?
          out
        end.join("/")
      end
    end
  end
end
