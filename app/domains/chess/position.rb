module Chess
  class Position
    Piece = Struct.new(:color, :type, :fen) do
      def to_s
        fen
      end
    end

    attr_reader :fen

    def self.from_fen(fen)
      fen_obj = fen.is_a?(Chess::FEN) ? fen : Chess::FEN.parse(fen)
      new(fen_obj)
    end

    def initialize(fen)
      unless fen.is_a?(Chess::FEN)
        raise ArgumentError, "expected Chess::FEN"
      end

      @fen = fen
      @piece_cache = build_piece_cache

      freeze
    end

    def piece_at(square)
      square_str = normalize_square(square)
      @piece_cache[square_str]
    end

    def side_to_move
      fen.active_color
    end

    def castling_rights
      fen.castling == "-" ? "" : fen.castling
    end

    def en_passant_target
      fen.en_passant
    end

    def clocks
      { halfmove: fen.halfmove_clock, fullmove: fen.fullmove_number }.freeze
    end

    def find_king(side)
      king_piece = side == :white ? "K" : "k"
      ("a".."h").each do |file|
        (1..8).each do |rank|
          sq = "#{file}#{rank}"
          return sq if piece_at(sq)&.to_s == king_piece
        end
      end
      nil
    end

    def game_status
      side = side_to_move
      return "checkmate" if Chess::Rules.checkmate?(self, side: side)
      return "stalemate" if Chess::Rules.stalemate?(self, side: side)
      return "check" if Chess::Rules.in_check?(self, side: side)
      "active"
    end

    private

    def build_piece_cache
      pieces = {}

      fen.board.each do |square, char|
        color, type = Chess::FEN::PIECES.fetch(char)
        pieces[square] = Piece.new(color, type, char).freeze
      end

      pieces.freeze
    end

    def normalize_square(square)
      if square.respond_to?(:to_s)
        s = square.to_s
        return s if s.match?(/\A[a-h][1-8]\z/)
      end

      raise ArgumentError, "invalid square: #{square.inspect}"
    end
  end
end
