module Chess
  module Rules
    module_function

    def legal_moves(position, from_sq, side:)
      LegalMoves.legal_moves(position, from_sq, side: side)
    end

    def apply_move(position, move)
      ApplyMove.call(position, move)
    end

    def in_check?(position, side:)
      Check.in_check?(position, side: side)
    end

    def checkmate?(position, side:)
      Endgame.checkmate?(position, side: side)
    end

    def stalemate?(position, side:)
      Endgame.stalemate?(position, side: side)
    end
  end
end
