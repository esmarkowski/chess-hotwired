module Chess
  module Rules
    module GeneratePseudoMoves
      DIRS_ROOK = [ [ 1, 0 ], [ -1, 0 ], [ 0, 1 ], [ 0, -1 ] ].freeze
      DIRS_BISHOP = [ [ 1, 1 ], [ 1, -1 ], [ -1, 1 ], [ -1, -1 ] ].freeze
      DIRS_QUEEN = (DIRS_ROOK + DIRS_BISHOP).freeze

      module_function

      def call(position, from_sq, side:)
        from = normalize_square(from_sq)
        piece = position.piece_at(from)
        return [] unless piece
        return [] unless piece.color == side

        case piece.type
        when :pawn then pawn_moves(position, from, side:)
        when :knight then knight_moves(position, from, side:)
        when :bishop then sliding_moves(position, from, side:, dirs: DIRS_BISHOP)
        when :rook then sliding_moves(position, from, side:, dirs: DIRS_ROOK)
        when :queen then sliding_moves(position, from, side:, dirs: DIRS_QUEEN)
        when :king then king_moves(position, from, side:)
        else
          []
        end
      end

      def normalize_square(square)
        s = square.to_s
        raise ArgumentError, "invalid square: #{square.inspect}" unless s.match?(/\A[a-h][1-8]\z/)

        s
      end

      def file_rank(square)
        [ square[0].ord - "a".ord, square[1].to_i - 1 ]
      end

      def square_for(file_index, rank_index)
        return nil unless file_index.between?(0, 7) && rank_index.between?(0, 7)

        file = ("a".ord + file_index).chr
        rank = (rank_index + 1).to_s
        "#{file}#{rank}"
      end

      def occupied_by_side?(position, square, side:)
        piece = position.piece_at(square)
        piece && piece.color == side
      end

      def occupied_by_enemy?(position, square, side:)
        piece = position.piece_at(square)
        piece && piece.color != side
      end

      def pawn_moves(position, from, side:)
        file_i, rank_i = file_rank(from)
        dir = side == :white ? 1 : -1
        start_rank = side == :white ? 1 : 6
        last_rank = side == :white ? 7 : 0

        moves = []

        one = square_for(file_i, rank_i + dir)
        if one && position.piece_at(one).nil?
          moves.concat(pawn_advance_moves(from, one, rank_i + dir, last_rank: last_rank))

          if rank_i == start_rank
            two = square_for(file_i, rank_i + 2 * dir)
            if two && position.piece_at(two).nil?
              moves << Chess::Move.new(from: from, to: two)
            end
          end
        end

        [ -1, 1 ].each do |df|
          capture_sq = square_for(file_i + df, rank_i + dir)
          next unless capture_sq
          next unless occupied_by_enemy?(position, capture_sq, side: side)

          moves.concat(pawn_advance_moves(from, capture_sq, rank_i + dir, last_rank: last_rank))
        end

        moves.concat(EnPassant.pseudo_moves_for_pawn(position, from, side: side))

        moves
      end

      def pawn_advance_moves(from, to, to_rank_index, last_rank:)
        return [ Chess::Move.new(from: from, to: to) ] unless to_rank_index == last_rank

        %w[q r b n].map { |p| Chess::Move.new(from: from, to: to, promotion: p) }
      end

      def knight_moves(position, from, side:)
        file_i, rank_i = file_rank(from)

        deltas = [
          [ 1, 2 ], [ 2, 1 ], [ 2, -1 ], [ 1, -2 ],
          [ -1, -2 ], [ -2, -1 ], [ -2, 1 ], [ -1, 2 ]
        ]

        deltas.filter_map do |df, dr|
          to = square_for(file_i + df, rank_i + dr)
          next unless to
          next if occupied_by_side?(position, to, side: side)

          Chess::Move.new(from: from, to: to)
        end
      end

      def king_moves(position, from, side:)
        file_i, rank_i = file_rank(from)

        moves = (-1..1).flat_map do |df|
          (-1..1).filter_map do |dr|
            next if df.zero? && dr.zero?

            to = square_for(file_i + df, rank_i + dr)
            next unless to
            next if occupied_by_side?(position, to, side: side)

            Chess::Move.new(from: from, to: to)
          end
        end

        moves.concat(Castling.pseudo_moves_for_king(position, from, side: side))

        moves
      end

      def sliding_moves(position, from, side:, dirs:)
        file_i, rank_i = file_rank(from)

        moves = []

        dirs.each do |df, dr|
          step = 1
          loop do
            to = square_for(file_i + df * step, rank_i + dr * step)
            break unless to

            break if occupied_by_side?(position, to, side: side)

            moves << Chess::Move.new(from: from, to: to)

            break if occupied_by_enemy?(position, to, side: side)

            step += 1
          end
        end

        moves
      end
    end
  end
end
