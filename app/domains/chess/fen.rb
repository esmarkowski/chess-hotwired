module Chess
  class FEN
    class ParseError < Chess::Error
    end

    PIECES = {
      "P" => [ :white, :pawn ],
      "N" => [ :white, :knight ],
      "B" => [ :white, :bishop ],
      "R" => [ :white, :rook ],
      "Q" => [ :white, :queen ],
      "K" => [ :white, :king ],
      "p" => [ :black, :pawn ],
      "n" => [ :black, :knight ],
      "b" => [ :black, :bishop ],
      "r" => [ :black, :rook ],
      "q" => [ :black, :queen ],
      "k" => [ :black, :king ]
    }.freeze

    CASTLING_ORDER = %w[K Q k q].freeze

    Square = Struct.new(:file, :rank) do
      def self.parse(str)
        return nil unless str.is_a?(String)
        return nil unless str.match?(/\A[a-h][1-8]\z/)

        new(str[0], str[1].to_i)
      end

      def to_s
        "#{file}#{rank}"
      end
    end

    attr_reader :board, :active_color, :castling, :en_passant, :halfmove_clock, :fullmove_number

    def self.parse(str)
      new(str)
    end

    def initialize(fen_string)
      unless fen_string.is_a?(String)
        raise ParseError, "FEN must be a String"
      end

      fields = fen_string.strip.split(/\s+/)
      unless fields.length == 6
        raise ParseError, "FEN must have 6 fields"
      end

      placement_field, active_color_field, castling_field, ep_field, halfmove_field, fullmove_field = fields

      @board = parse_placement(placement_field)
      @active_color = parse_active_color(active_color_field)
      @castling = parse_castling(castling_field)
      @en_passant = parse_en_passant(ep_field)
      @halfmove_clock = parse_halfmove(halfmove_field)
      @fullmove_number = parse_fullmove(fullmove_field)

      freeze
    end

    def to_s
      [
        serialize_placement,
        serialize_active_color,
        serialize_castling,
        serialize_en_passant,
        halfmove_clock.to_s,
        fullmove_number.to_s
      ].join(" ")
    end

    def to_fen
      to_s
    end

    private

    def parse_placement(field)
      ranks = field.split("/")
      unless ranks.length == 8
        raise ParseError, "piece placement must have 8 ranks"
      end

      board = {}
      ranks.each_with_index do |rank_str, rank_index|
        fen_rank = 8 - rank_index
        file_index = 0

        rank_str.each_char do |ch|
          if ch.match?(/\A[1-8]\z/)
            file_index += ch.to_i
            next
          end

          piece = PIECES[ch]
          raise ParseError, "invalid piece character: #{ch.inspect}" unless piece

          file = ("a".ord + file_index).chr
          square = "#{file}#{fen_rank}"
          board[square] = ch
          file_index += 1
        end

        unless file_index == 8
          raise ParseError, "rank #{fen_rank} must have 8 files"
        end
      end

      board.freeze
    end

    def parse_active_color(field)
      case field
      when "w" then :white
      when "b" then :black
      else
        raise ParseError, "active color must be 'w' or 'b'"
      end
    end

    def parse_castling(field)
      return "-" if field == "-"

      unless field.match?(/\A[KQkq]+\z/)
        raise ParseError, "invalid castling rights"
      end

      chars = field.chars.uniq
      unless chars.length == field.length
        raise ParseError, "duplicate castling rights"
      end

      CASTLING_ORDER.select { |c| chars.include?(c) }.join.freeze
    end

    def parse_en_passant(field)
      return nil if field == "-"

      square = Square.parse(field)
      raise ParseError, "invalid en-passant target" unless square

      # In FEN, en-passant target squares are only on rank 3 (for black to capture)
      # or rank 6 (for white to capture).
      unless [ 3, 6 ].include?(square.rank)
        raise ParseError, "invalid en-passant target rank"
      end

      square.to_s.freeze
    end

    def parse_halfmove(field)
      unless field.match?(/\A\d+\z/)
        raise ParseError, "halfmove clock must be a non-negative integer"
      end

      value = field.to_i
      raise ParseError, "halfmove clock must be >= 0" if value.negative?

      value
    end

    def parse_fullmove(field)
      unless field.match?(/\A\d+\z/)
        raise ParseError, "fullmove number must be a positive integer"
      end

      value = field.to_i
      raise ParseError, "fullmove number must be >= 1" if value < 1

      value
    end

    def serialize_placement
      (8).downto(1).map do |rank|
        empties = 0
        out = +""

        ("a".."h").each do |file|
          square = "#{file}#{rank}"
          piece = board[square]

          if piece
            if empties.positive?
              out << empties.to_s
              empties = 0
            end
            out << piece
          else
            empties += 1
          end
        end

        out << empties.to_s if empties.positive?
        out
      end.join("/")
    end

    def serialize_active_color
      active_color == :white ? "w" : "b"
    end

    def serialize_castling
      castling == "-" || castling.empty? ? "-" : castling
    end

    def serialize_en_passant
      en_passant.nil? ? "-" : en_passant
    end
  end
end
