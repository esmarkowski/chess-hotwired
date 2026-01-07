module Chess
  module Rules
    module LegalMoves
      module_function

      def legal_moves(position, from_sq, side:)
        pseudo = GeneratePseudoMoves.call(position, from_sq, side: side)

        pseudo.select do |move|
          moving_piece = position.piece_at(move.from)
          if moving_piece && Castling.castling_move?(moving_piece, from: move.from.to_s, to: move.to.to_s)
            next false if Check.in_check?(position, side: side)

            intermediate = Castling.intermediate_king_square(from: move.from.to_s, to: move.to.to_s)
            if intermediate
              intermediate_position = ApplyMove.call(position, Chess::Move.new(from: move.from, to: intermediate))
              next false if Check.in_check?(intermediate_position, side: side)
            end
          end

          next_position = ApplyMove.call(position, move)
          !Check.in_check?(next_position, side: side)
        end
      end

      def all_legal_moves(position, side:)
        moves = []

        position.fen.board.each_key do |from|
          piece = position.piece_at(from)
          next unless piece
          next unless piece.color == side

          moves.concat(legal_moves(position, from, side: side))
        end

        moves
      end
    end
  end
end
