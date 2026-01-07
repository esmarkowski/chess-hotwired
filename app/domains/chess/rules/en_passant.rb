module Chess
  module Rules
    module EnPassant
      module_function

      def pseudo_moves_for_pawn(position, from, side:)
        ep = position.en_passant_target
        return [] unless ep

        file_i, rank_i = GeneratePseudoMoves.file_rank(from)
        dir = side == :white ? 1 : -1

        [ -1, 1 ].filter_map do |df|
          to = GeneratePseudoMoves.square_for(file_i + df, rank_i + dir)
          next unless to
          next unless to == ep

          captured_sq = captured_square_for(ep, side: side)
          captured_piece = position.piece_at(captured_sq)
          next unless captured_piece&.type == :pawn && captured_piece.color != side

          Chess::Move.new(from: from, to: to)
        end
      end

      def en_passant_capture?(position, moving_piece, from:, to:)
        return false unless moving_piece.type == :pawn
        return false unless from[0] != to[0]
        return false unless position.en_passant_target == to

        position.piece_at(to).nil?
      end

      def captured_square_for(ep_target_square, side:)
        file = ep_target_square[0]
        rank = ep_target_square[1].to_i
        captured_rank = side == :white ? (rank - 1) : (rank + 1)
        "#{file}#{captured_rank}"
      end
    end
  end
end
