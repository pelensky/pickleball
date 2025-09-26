require_relative "game"

module Pickleball
  class GameFactory
    def self.create_from_solution(solution)
      solution.map.with_index do |game_config, index|
        serving_team, receiving_team = game_config
        Game.new(index + 1, serving_team, receiving_team)
      end
    end

  end
end
