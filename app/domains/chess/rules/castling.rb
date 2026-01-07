module Chess
  module Rules
    module Castling
      module_function

      def pseudo_moves_for_king(position, from, side:)
        king_from = side == :white ? "e1" : "e8"
        return [] unless from == king_from

        king_piece = position.piece_at(king_from)
        return [] unless king_piece&.type == :king && king_piece.color == side

        rights = position.castling_rights
        moves = []

        if side == :white
          moves << Chess::Move.new(from: "e1", to: "g1") if can_kingside?(position, rights, side: :white)
          moves << Chess::Move.new(from: "e1", to: "c1") if can_queenside?(position, rights, side: :white)
        else
          moves << Chess::Move.new(from: "e8", to: "g8") if can_kingside?(position, rights, side: :black)
          moves << Chess::Move.new(from: "e8", to: "c8") if can_queenside?(position, rights, side: :black)
        end

        moves
      end

      def castling_move?(moving_piece, from:, to:)
        return false unless moving_piece.type == :king
        return false unless from[1] == to[1]

        (from[0].ord - to[0].ord).abs == 2
      end

      def rook_move_for_castle(from:, to:)
        case [ from, to ]
        when [ "e1", "g1" ] then [ "h1", "f1" ]
        when [ "e1", "c1" ] then [ "a1", "d1" ]
        when [ "e8", "g8" ] then [ "h8", "f8" ]
        when [ "e8", "c8" ] then [ "a8", "d8" ]
        else
          nil
        end
      end

      def intermediate_king_square(from:, to:)
        case [ from, to ]
        when [ "e1", "g1" ] then "f1"
        when [ "e1", "c1" ] then "d1"
        when [ "e8", "g8" ] then "f8"
        when [ "e8", "c8" ] then "d8"
        else
          nil
        end
      end

      def can_kingside?(position, rights, side:)
        need = side == :white ? "K" : "k"
        return false unless rights.include?(need)

        rook_sq = side == :white ? "h1" : "h8"
        empty_sqs = side == :white ? %w[f1 g1] : %w[f8 g8]

        rook = position.piece_at(rook_sq)
        rook&.type == :rook && rook.color == side && empty_sqs.all? { |sq| position.piece_at(sq).nil? }
      end

      def can_queenside?(position, rights, side:)
        need = side == :white ? "Q" : "q"
        return false unless rights.include?(need)

        rook_sq = side == :white ? "a1" : "a8"
        empty_sqs = side == :white ? %w[b1 c1 d1] : %w[b8 c8 d8]

        rook = position.piece_at(rook_sq)
        rook&.type == :rook && rook.color == side && empty_sqs.all? { |sq| position.piece_at(sq).nil? }
      end
    end
  end
end
