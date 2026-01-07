module Chess
  module Rules
    module Endgame
      module_function

      def checkmate?(position, side:)
        Check.in_check?(position, side: side) && LegalMoves.all_legal_moves(position, side: side).empty?
      end

      def stalemate?(position, side:)
        !Check.in_check?(position, side: side) && LegalMoves.all_legal_moves(position, side: side).empty?
      end
    end
  end
end
