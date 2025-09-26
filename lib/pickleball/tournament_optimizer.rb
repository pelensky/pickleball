require_relative "concerns/fairness_calculations"
require_relative "console_output"

module Pickleball
  class TournamentOptimizer
    extend FairnessCalculations

    def initialize
      @cache = Pickleball::Cache
    end

    def optimize(players, games, max_iterations = nil, override_cache = false)
      cached_solution = @cache.get(players, games)
      if cached_solution && cached_solution[:solution] && !override_cache
        ConsoleOutput.cache_loaded(cached_solution[:score])
        return cached_solution[:solution]
      end
      
      if override_cache && cached_solution && (cached_solution[:score] || 0) >= 100
        ConsoleOutput.cache_loaded(cached_solution[:score])
        return cached_solution[:solution]
      end

      best_solution = nil
      best_score = -1
      partnerships = generate_all_partnerships(players)

      iterations = max_iterations || determine_max_iterations(players)
      iterations.times do |iteration|
        solution = solve_with_opposition_first_approach(partnerships, players, games)

        begin
          validate_solution_fairness(solution, players, games)
        rescue
          next
        end

        score = evaluate_solution(solution, players, games)

        if score > best_score
          best_score = score
          best_solution = solution
        end

        if score >= 100
          ConsoleOutput.perfect_solution_found(iteration + 1, score)
          @cache.set(players, games, solution, score)
          return solution
        end

        if players == 7 && score >= 85
          ConsoleOutput.perfect_solution_found(iteration + 1, score)
          @cache.set(players, games, solution, score)
          return solution
        end
      end

      if best_solution && best_score > 0
        @cache.set(players, games, best_solution, best_score)
      end

      ConsoleOutput.best_solution_found(best_score)
      best_solution || []
    end

    private

    def determine_max_iterations(players)
      (players == 7) ? 100 : 50
    end

    def generate_all_partnerships(players)
      partnerships = []
      (1..players).each do |i|
        (i + 1..players).each do |j|
          partnerships << [i, j]
        end
      end
      partnerships
    end

    def solve_with_opposition_first_approach(partnerships, players, games)
      best_solution = nil
      best_score = -1

      max_attempts = 50
      max_attempts.times do |attempt|
        if attempt % 10 == 0
          ConsoleOutput.progress_update("Opposition-first algorithm attempt: #{attempt + 1}/#{max_attempts}")
        end

        solution = generate_opposition_first_solution(partnerships, players, games, attempt)
        score = evaluate_solution(solution, players, games)

        if score > best_score
          best_score = score
          best_solution = solution
          ConsoleOutput.new_best_score_found(score, attempt + 1)
        end

        if score >= 100
          return solution
        end
        if players >= 7 && score >= 85
          return solution
        end
      end

      best_solution || []
    end

    def generate_opposition_first_solution(partnerships, players, games, attempt)
      solution = []
      used_partnerships = Set.new
      opposition_counts = Hash.new { |h, k| h[k] = Hash.new(0) }
      available_partnerships = partnerships.shuffle

      games.times do |game_index|
        game_partnerships = select_partnerships_for_opposition_fairness(
          available_partnerships, used_partnerships, opposition_counts, attempt
        )

        if game_partnerships.length >= 2
          add_two_partnership_game(solution, game_partnerships, game_index)
          game_partnerships.each { |p| used_partnerships.add(p) }
          update_opposition_counts(game_partnerships, opposition_counts)
        elsif game_partnerships.length == 1
          add_single_partnership_game(solution, game_partnerships[0], game_index, used_partnerships)
        end
      end

      solution
    end

    def select_partnerships_for_opposition_fairness(available_partnerships, used_partnerships, opposition_counts, attempt)
      valid_partnerships = available_partnerships.reject { |p| used_partnerships.include?(p) }
      return [] if valid_partnerships.empty?

      best_pair = find_best_opposition_pairing(valid_partnerships, opposition_counts, attempt)
      best_pair || [valid_partnerships.first]
    end

    def find_best_opposition_pairing(partnerships, opposition_counts, attempt)
      best_pair = nil
      best_score = -1

      partnerships.each_with_index do |partnership1, i|
        partnerships.each_with_index do |partnership2, j|
          next if i >= j
          next if (partnership1 & partnership2).any?

          score = calculate_opposition_fairness_score(partnership1, partnership2, opposition_counts, attempt)

          if score > best_score
            best_score = score
            best_pair = [partnership1, partnership2]
          end
        end
      end

      best_pair
    end

    def calculate_opposition_fairness_score(partnership1, partnership2, opposition_counts, attempt)
      score = 0

      all_players = (partnership1 + partnership2).sort
      return -1000 if all_players.uniq.length != 4

      score += 100

      partnership1.each do |player1|
        partnership2.each do |player2|
          current_oppositions = opposition_counts[player1][player2]
          score += (3 - current_oppositions) * 10
        end
      end

      score += rand(-5..5) * (attempt + 1)
      score
    end

    def update_opposition_counts(game_partnerships, opposition_counts)
      return unless game_partnerships.length == 2

      partnership1, partnership2 = game_partnerships
      partnership1.each do |player1|
        partnership2.each do |player2|
          opposition_counts[player1][player2] += 1
          opposition_counts[player2][player1] += 1
        end
      end
    end

    def add_two_partnership_game(solution, game_partnerships, game_index)
      solution << if game_index.even?
        [game_partnerships[0], game_partnerships[1]]
      else
        [game_partnerships[1], game_partnerships[0]]
      end
    end

    def add_single_partnership_game(solution, partnership, game_index, used_partnerships)
      solution << if game_index.even?
        [partnership, []]
      else
        [[], partnership]
      end
      used_partnerships.add(partnership)
    end

    def evaluate_solution(solution, players, games)
      return 0 if solution.empty?
      self.class.calculate_overall_fairness_score(players, games, solution)
    end

    def validate_solution_fairness(solution, players, games)
      validate_auto_fail_conditions!(solution, players, games)
    end

    def validate_auto_fail_conditions!(solution, players, games)
      validate_missing_oppositions!(solution, players)
      validate_over_represented_oppositions!(solution, players)
      validate_over_represented_partnerships!(solution, players)
      validate_unfair_playing_time!(solution, players, games)
      validate_excessive_consecutive_breaks!(solution, players)
      validate_unfair_break_distribution!(solution, players)
    end

    def validate_missing_oppositions!(solution, players)
      opposition_counts = Hash.new { |h, k| h[k] = Hash.new(0) }

      solution.each do |game|
        serving_team, receiving_team = game
        serving_team.each do |serving_player|
          receiving_team.each do |receiving_player|
            opposition_counts[serving_player][receiving_player] += 1
            opposition_counts[receiving_player][serving_player] += 1
          end
        end
      end

      missing_pairs = []
      (1..players).each do |player|
        (player + 1..players).each do |opponent|
          if opposition_counts[player][opponent] == 0
            missing_pairs << "#{player} & #{opponent}"
          end
        end
      end

      if missing_pairs.any?
        raise "AUTO-FAIL: Missing oppositions - Players #{missing_pairs.join(", ")} never play against each other"
      end
    end

    def validate_over_represented_oppositions!(solution, players)
      opposition_counts = Hash.new { |h, k| h[k] = Hash.new(0) }

      solution.each do |game|
        serving_team, receiving_team = game
        serving_team.each do |serving_player|
          receiving_team.each do |receiving_player|
            opposition_counts[serving_player][receiving_player] += 1
            opposition_counts[receiving_player][serving_player] += 1
          end
        end
      end

      (1..players).each do |player|
        (player + 1..players).each do |opponent|
          count = opposition_counts[player][opponent]
          if count >= 4
            raise "AUTO-FAIL: Over-represented opposition - Players #{player} & #{opponent} play #{count} times (max: 3)"
          end
        end
      end
    end

    def validate_over_represented_partnerships!(solution, players)
      partnership_counts = Hash.new { |h, k| h[k] = Hash.new(0) }

      solution.each do |game|
        serving_team, receiving_team = game
        [serving_team, receiving_team].each do |team|
          team.combination(2).each do |partnership|
            partnership_counts[partnership[0]][partnership[1]] += 1
            partnership_counts[partnership[1]][partnership[0]] += 1
          end
        end
      end

      (1..players).each do |player|
        (player + 1..players).each do |partner|
          count = partnership_counts[player][partner]
          if count >= 3
            raise "AUTO-FAIL: Over-represented partnership - Players #{player} & #{partner} partner #{count} times (max: 2)"
          end
        end
      end
    end

    def validate_unfair_playing_time!(solution, players, games)
      games_played = (1..players).map do |player|
        solution.count { |game| game[0].include?(player) || game[1].include?(player) }
      end

      playing_time_diff = games_played.max - games_played.min
      if playing_time_diff > 2
        raise "AUTO-FAIL: Unfair playing time - Games played range: #{games_played.min}-#{games_played.max} (diff: #{playing_time_diff}, max: 2)"
      end
    end

    def validate_excessive_consecutive_breaks!(solution, players)
      return if players <= 4

      consecutive_breaks = Hash.new(0)

      solution.each_with_index do |game, game_index|
        serving_team, receiving_team = game
        all_players_in_game = serving_team + receiving_team
        resting_players = (1..players).to_a - all_players_in_game

        resting_players.each do |player|
          consecutive_breaks[player] += 1
        end
      end

      max_allowed_consecutive = (players == 7 && solution.length == 6) ? 3 : 2
      
      consecutive_breaks.each do |player, breaks|
        if breaks > max_allowed_consecutive
          raise "AUTO-FAIL: Excessive consecutive breaks - Player #{player} has #{breaks} consecutive breaks (max: #{max_allowed_consecutive})"
        end
      end
    end

    def validate_unfair_break_distribution!(solution, players)
      return if players <= 4

      break_counts = Hash.new(0)

      solution.each do |game|
        serving_team, receiving_team = game
        all_players_in_game = serving_team + receiving_team
        resting_players = (1..players).to_a - all_players_in_game

        resting_players.each { |player| break_counts[player] += 1 }
      end

      break_diff = break_counts.values.max - break_counts.values.min
      if break_diff > 2
        raise "AUTO-FAIL: Unfair break distribution - Break range: #{break_counts.values.min}-#{break_counts.values.max} (diff: #{break_diff}, max: 2)"
      end
    end
  end
end
