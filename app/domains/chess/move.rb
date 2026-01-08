module Chess
  class Move
    attr_reader :from, :to, :promotion

    def initialize(from:, to:, promotion: nil)
      @from = from
      @to = to
      @promotion = promotion

      freeze
    end

    def ==(other)
      other.is_a?(Chess::Move) &&
        from.to_s == other.from.to_s &&
        to.to_s == other.to.to_s &&
        promotion.to_s == other.promotion.to_s
    end

    alias eql? ==

    def hash
      [ from.to_s, to.to_s, promotion.to_s ].hash
    end

    def to_uci
      "#{from}#{to}#{promotion}".strip
    end
  end
end
