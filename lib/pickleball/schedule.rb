require_relative "concerns/fairness_calculations"
require_relative "tournament_optimizer"
require_relative "game_factory"
require_relative "player_stats_calculator"

module Pickleball
  class Schedule
    extend FairnessCalculations

    attr_reader :players, :games, :number_of_players, :number_of_games

    def initialize(number_of_players, number_of_games, override_cache = false)
      @number_of_players = number_of_players
      @number_of_games = number_of_games
      @override_cache = override_cache
      @solution = solve_tournament
      @games = create_games_from_solution
      @players = calculate_player_stats
      validate_fairness!
    end

    def player_stats
      @players
    end

    public

    def validate_fairness_for_testing!
      validate_fairness!
    end

    private

    def solve_tournament
      return [] if @number_of_players < 2
      TournamentOptimizer.new.optimize(@number_of_players, @number_of_games, nil, @override_cache)
    end

    def create_games_from_solution
      GameFactory.create_from_solution(@solution)
    end

    def calculate_player_stats
      PlayerStatsCalculator.calculate(@games, @number_of_players)
    end

    def validate_fairness!
      score = self.class.calculate_overall_fairness_score(@number_of_players, @number_of_games, @games.map { |g| [g.serving_players, g.receiving_players] })

      if score < 95
        ConsoleOutput.fairness_validation_failed(@number_of_players, @number_of_games, "Pickleball schedule fairness score: #{score} (#{self.class.determine_fairness_status(score)})")
      end
    end
  end
end
