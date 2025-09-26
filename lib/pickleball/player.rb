module Pickleball
  class Player
    attr_reader :id, :serve_count, :receive_count, :partners, :opponents

    def initialize(id)
      @id = id
      @serve_count = 0
      @receive_count = 0
      @partners = Hash.new(0)
      @opponents = Hash.new(0)
    end

    def increment_serve_count
      @serve_count += 1
    end

    def increment_receive_count
      @receive_count += 1
    end

    def add_partner(player_id)
      @partners[player_id] += 1 unless player_id == @id
    end

    def add_opponent(player_id)
      @opponents[player_id] += 1 unless player_id == @id
    end

    def partner_count_with(player_id)
      @partners[player_id] || 0
    end

    def opponent_count_with(player_id)
      @opponents[player_id] || 0
    end

    def break_count(total_games)
      total_games - (@serve_count + @receive_count)
    end
  end
end
