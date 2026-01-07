module Chess
  module Rules
    module Check
      module_function

      def in_check?(position, side:)
        king_square = find_king_square(position, side: side)
        return false unless king_square

        square_attacked?(position, king_square, by_side: opponent(side))
      end

      def square_attacked?(position, square, by_side:)
        board = position.fen.board
        board.each do |from, fen_char|
          piece_color, piece_type = Chess::FEN::PIECES.fetch(fen_char)
          next unless piece_color == by_side

          return true if attacks_square?(position, from, piece_type, square, by_side: by_side)
        end

        false
      end

      def attacks_square?(position, from, piece_type, target, by_side:)
        from_file = from[0].ord - "a".ord
        from_rank = from[1].to_i - 1
        target_file = target[0].ord - "a".ord
        target_rank = target[1].to_i - 1

        df = target_file - from_file
        dr = target_rank - from_rank

        case piece_type
        when :pawn
          pawn_dir = by_side == :white ? 1 : -1
          dr == pawn_dir && df.abs == 1
        when :knight
          (df.abs == 1 && dr.abs == 2) || (df.abs == 2 && dr.abs == 1)
        when :king
          df.abs <= 1 && dr.abs <= 1 && !(df.zero? && dr.zero?)
        when :bishop
          sliding_attack?(position, from, target, dirs: GeneratePseudoMoves::DIRS_BISHOP)
        when :rook
          sliding_attack?(position, from, target, dirs: GeneratePseudoMoves::DIRS_ROOK)
        when :queen
          sliding_attack?(position, from, target, dirs: GeneratePseudoMoves::DIRS_QUEEN)
        else
          false
        end
      end

      def sliding_attack?(position, from, target, dirs:)
        from_file = from[0].ord - "a".ord
        from_rank = from[1].to_i - 1

        dirs.any? do |df, dr|
          step = 1
          loop do
            sq = GeneratePseudoMoves.square_for(from_file + df * step, from_rank + dr * step)
            break false unless sq
            break true if sq == target

            break false if position.piece_at(sq)

            step += 1
          end
        end
      end

      def find_king_square(position, side:)
        king_char = side == :white ? "K" : "k"
        position.fen.board.each do |square, char|
          return square if char == king_char
        end

        nil
      end

      def opponent(side)
        side == :white ? :black : :white
      end
    end
  end
end
