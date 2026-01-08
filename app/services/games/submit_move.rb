module Games
  class SubmitMove
    class Error < StandardError; end
    class NotPlayer < Error; end
    class NotYourTurn < Error; end
    class IllegalMove < Error; end

    Result = Struct.new(:game, :move_record, :position_before, :position_after) do
      def fen
        position_after.fen.to_s
      end
    end

    def self.call(game:, user:, from:, to:, promotion: nil)
      new(game: game, user: user, from: from, to: to, promotion: promotion).call
    end

    def initialize(game:, user:, from:, to:, promotion: nil)
      @game = game
      @user = user
      @from = from.to_s
      @to = to.to_s
      @promotion = promotion
    end

    def call
      position_before = Chess::Position.from_fen(@game.fen)

      side = if @user && @game.white_user_id == @user.id && @game.black_user_id == @user.id
        position_before.side_to_move
      else
        @game.side_for(@user)
      end

      raise NotPlayer, "not a player" unless side

      unless position_before.side_to_move == side
        raise NotYourTurn, "not your turn"
      end

      requested_move = Chess::Move.new(from: @from, to: @to, promotion: @promotion)

      legal = Chess::Rules.legal_moves(position_before, requested_move.from, side: side)
      matched = legal.find { |m| m == requested_move }
      raise IllegalMove, "illegal move" unless matched

      position_after = Chess::Rules.apply_move(position_before, matched)

      move_record = nil

      Game.transaction do
        @game.lock!

        @game.update!(
          fen: position_after.fen.to_s,
          status: derive_status(position_after),
          result: derive_result(side: side, position: position_after)
        )

        ply = @game.move_records.maximum(:ply).to_i + 1

        # Detect captured piece at destination square
        captured = position_before.piece_at(matched.to)&.to_s

        moving_piece = position_before.piece_at(matched.from)

        # Check for en passant capture
        is_en_passant = false
        if captured.nil? && moving_piece&.type == :pawn
          from_file = matched.from.to_s[0]
          to_file = matched.to.to_s[0]
          # If pawn moves diagonally without regular capture, it's en passant
          if from_file != to_file
            # En passant captures opposite color pawn
            captured = moving_piece.color == :white ? "p" : "P"
            is_en_passant = true
          end
        end

        # Detect castling
        castling_side = detect_castling(moving_piece, from: matched.from, to: matched.to)

        # Detect check, checkmate, stalemate (from resulting position)
        next_side = position_after.side_to_move
        is_check = Chess::Rules.in_check?(position_after, side: next_side)
        is_checkmate = Chess::Rules.checkmate?(position_after, side: next_side)
        is_stalemate = Chess::Rules.stalemate?(position_after, side: next_side)

        move_record = MoveRecord.create!(
          game: @game,
          user: @user,
          ply: ply,
          uci: uci_for(matched),
          piece: moving_piece&.to_s || "",
          captured_piece: captured || "",
          fen_after: position_after.fen.to_s,
          is_check: is_check,
          is_checkmate: is_checkmate,
          is_stalemate: is_stalemate,
          castling_side: castling_side,
          is_en_passant: is_en_passant
        )
      end

      Result.new(@game, move_record, position_before, position_after)
    end

    private

    def derive_status(position)
      next_side = position.side_to_move

      if Chess::Rules.checkmate?(position, side: next_side)
        "checkmate"
      elsif Chess::Rules.stalemate?(position, side: next_side)
        "stalemate"
      elsif Chess::Rules.in_check?(position, side: next_side)
        "check"
      else
        "active"
      end
    end

    def derive_result(side:, position:)
      next_side = position.side_to_move

      if Chess::Rules.checkmate?(position, side: next_side)
        side == :white ? "1-0" : "0-1"
      elsif Chess::Rules.stalemate?(position, side: next_side)
        "1/2-1/2"
      else
        nil
      end
    end

    def uci_for(move)
      "#{move.from}#{move.to}#{move.promotion}".delete(" ")
    end

    def detect_castling(moving_piece, from:, to:)
      return nil unless moving_piece&.type == :king
      return nil unless from[1] == to[1] # Same rank

      file_diff = (from[0].ord - to[0].ord).abs
      return nil unless file_diff == 2

      # King moved 2 squares horizontally = castling
      if to[0] > from[0]
        "kingside"
      else
        "queenside"
      end
    end
  end
end
