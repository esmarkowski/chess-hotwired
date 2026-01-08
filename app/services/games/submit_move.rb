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

        move_record = MoveRecord.create!(
          game: @game,
          user: @user,
          ply: ply,
          uci: uci_for(matched),
          piece: position_before.piece_at(matched.from)&.to_s || "",
          fen_after: position_after.fen.to_s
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
  end
end
