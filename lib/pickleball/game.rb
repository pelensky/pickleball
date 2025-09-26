module Pickleball
  class Game
    attr_reader :game_number, :serving_team, :receiving_team

    def initialize(game_number, serving_team, receiving_team)
      @game_number = game_number
      @serving_team = serving_team
      @receiving_team = receiving_team
    end

    def serving_players
      @serving_team
    end

    def receiving_players
      @receiving_team
    end

    def all_players
      @serving_team + @receiving_team
    end

    def player_position(player_id)
      if @serving_team.include?(player_id)
        "Serving"
      else
        "Receiving"
      end
    end
  end
end
