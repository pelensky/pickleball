module Pickleball
  module FairnessCalculations
    def calculate_playing_time_metrics(players, solution)
      games_played = (1..players).map do |player|
        solution.count { |game| game[0].include?(player) || game[1].include?(player) }
      end
      playing_time_diff = games_played.max - games_played.min

      total_games = solution.length
      expected_games_per_player = total_games

      if players > 4
        total_breaks = total_games * (players - 4)
        expected_breaks_per_player = total_breaks.to_f / players
        expected_games_per_player = total_games - expected_breaks_per_player
      end
      max_allowed_diff = case expected_games_per_player
      when 0..3 then 1
      when 3..5 then 2
      else 2
      end
      playing_time_status = (playing_time_diff <= max_allowed_diff) ? "FAIR" : "UNFAIR"
      playing_time_details = "Games played range: #{games_played.min}-#{games_played.max} (diff: #{playing_time_diff}, expected: #{expected_games_per_player.round(2)})"

      {status: playing_time_status, details: playing_time_details, diff: playing_time_diff}
    end

    def calculate_partnership_metrics(players, solution)
      partnership_counts = {}
      (1..players).each do |player|
        partnership_counts[player] = {}
        (1..players).each do |partner|
          next if player == partner
          count = solution.count { |game|
            (game[0].include?(player) && game[0].include?(partner)) ||
              (game[1].include?(player) && game[1].include?(partner))
          }
          partnership_counts[player][partner] = count
        end
      end

      all_partnerships = partnership_counts.values.flat_map(&:values)
      partnership_diff = all_partnerships.max - all_partnerships.min
      missing_partnerships = all_partnerships.count(0)
      partnerships_status = (partnership_diff <= 1 && missing_partnerships == 0) ? "FAIR" : "UNFAIR"
      partnerships_details = "Partnership range: #{all_partnerships.min}-#{all_partnerships.max} (diff: #{partnership_diff}), Missing: #{missing_partnerships}"

      {status: partnerships_status, details: partnerships_details, diff: partnership_diff, missing: missing_partnerships}
    end

    def calculate_opposition_metrics(players, solution)
      opposition_counts = {}
      (1..players).each do |player|
        opposition_counts[player] = {}
        (1..players).each do |opponent|
          next if player == opponent
          count = solution.count { |game|
            (game[0].include?(player) && game[1].include?(opponent)) ||
              (game[1].include?(player) && game[0].include?(opponent))
          }
          opposition_counts[player][opponent] = count
        end
      end

      all_opposition_counts = opposition_counts.values.flat_map(&:values)
      opposition_diff = all_opposition_counts.max - all_opposition_counts.min
      opposition_status = (opposition_diff <= 2) ? "FAIR" : "UNFAIR"
      opposition_details = "Opposition range: #{all_opposition_counts.min}-#{all_opposition_counts.max} (diff: #{opposition_diff})"

      {status: opposition_status, details: opposition_details, diff: opposition_diff}
    end

    def calculate_serve_receive_metrics(players, solution)
      serve_counts = (1..players).map { |player| solution.count { |game| game[0].include?(player) } }
      receive_counts = (1..players).map { |player| solution.count { |game| game[1].include?(player) } }
      serve_diff = serve_counts.max - serve_counts.min
      receive_diff = receive_counts.max - receive_counts.min
      serve_receive_status = (serve_diff <= 3 && receive_diff <= 3) ? "FAIR" : "UNFAIR"
      serve_receive_details = "Serve range: #{serve_counts.min}-#{serve_counts.max} (diff: #{serve_diff}), Receive range: #{receive_counts.min}-#{receive_counts.max} (diff: #{receive_diff})"

      {status: serve_receive_status, details: serve_receive_details, serve_diff: serve_diff, receive_diff: receive_diff}
    end

    def calculate_break_metrics(players, solution)
      break_counts = (1..players).map do |player|
        solution.count { |game| !game[0].include?(player) && !game[1].include?(player) }
      end
      break_diff = break_counts.max - break_counts.min
      breaks_status = (break_diff <= 2) ? "FAIR" : "UNFAIR"
      breaks_details = "Break range: #{break_counts.min}-#{break_counts.max} (diff: #{break_diff})"

      {status: breaks_status, details: breaks_details, diff: break_diff}
    end

    def calculate_partnership_violation_penalty(players, solution)
      partnership_counts = {}
      (1..players).each do |player|
        partnership_counts[player] = {}
        (1..players).each do |partner|
          next if player == partner
          count = solution.count { |game|
            (game[0].include?(player) && game[0].include?(partner)) ||
              (game[1].include?(player) && game[1].include?(partner))
          }
          partnership_counts[player][partner] = count
        end
      end

      total_penalty = 0

      expected_partnerships = calculate_expected_partnerships(players, solution.length)

      (1..players).each do |player|
        (player + 1..players).each do |partner|
          count = partnership_counts[player][partner]
          if count == 0
            total_penalty -= 3
          elsif count > expected_partnerships
            total_penalty -= (count - expected_partnerships) * 2
          end
        end
      end

      total_penalty
    end

    def calculate_expected_partnerships(players, games)
      total_partnerships = games * 2
      total_possible_partnerships = players * (players - 1) / 2

      if total_partnerships >= total_possible_partnerships
        (total_partnerships.to_f / total_possible_partnerships).round
      else
        1
      end
    end

    def calculate_partnership_score(players, solution)
      partnership_violation_penalty = calculate_partnership_violation_penalty(players, solution)
      base_partnership_score = 30

      total_partnerships = solution.length * 2
      total_possible_partnerships = players * (players - 1) / 2

      if total_partnerships < total_possible_partnerships
        30
      else
        [base_partnership_score + partnership_violation_penalty, 0].max
      end
    end

    def calculate_opposition_score(players, solution)
      opposition_violation_penalty = calculate_opposition_violation_penalty(players, solution)
      base_opposition_score = 40
      [base_opposition_score + opposition_violation_penalty, 0].max
    end

    def calculate_opposition_violation_penalty(players, solution)
      opposition_counts = {}
      (1..players).each do |player|
        opposition_counts[player] = {}
        (1..players).each do |opponent|
          next if player == opponent
          count = solution.count { |game|
            (game[0].include?(player) && game[1].include?(opponent)) ||
              (game[1].include?(player) && game[0].include?(opponent))
          }
          opposition_counts[player][opponent] = count
        end
      end

      total_penalty = 0

      expected_oppositions = calculate_expected_oppositions(players, solution.length)

      (1..players).each do |player|
        (player + 1..players).each do |opponent|
          count = opposition_counts[player][opponent]
          if count == 0
            total_penalty -= 10
          elsif count >= 4
            total_penalty -= (count - 3) * 20
          elsif count == 3 && expected_oppositions == 2
            total_penalty -= 1
          elsif count == 2 && expected_oppositions == 1
            total_penalty -= 1
          end
        end
      end

      total_penalty
    end

    def calculate_expected_oppositions(players, games)
      total_oppositions = games * 4
      total_possible_oppositions = players * (players - 1) / 2

      if total_oppositions >= total_possible_oppositions
        (total_oppositions.to_f / total_possible_oppositions).round
      else
        1
      end
    end

    def calculate_consecutive_break_penalty(players, solution)
      total_penalty = 0

      (1..players).each do |player|
        consecutive_breaks = 0

        solution.each do |game|
          if !game[0].include?(player) && !game[1].include?(player)
            consecutive_breaks += 1
          else
            if consecutive_breaks > 1
              total_penalty -= case consecutive_breaks
              when 2 then 5
              when 3 then 20
              when 4 then 30
              else 40
              end
            end
            consecutive_breaks = 0
          end
        end

        if consecutive_breaks > 1
          total_penalty -= case consecutive_breaks
          when 2 then 2
          when 3 then 5
          when 4 then 10
          else 15
          end
        end
      end

      total_penalty
    end

    def calculate_early_start_bonus(players, solution)
      return 0 if solution.empty?

      first_game = solution[0]
      first_game_players = first_game[0] + first_game[1]
      resting_players = (1..players).to_a - first_game_players

      return 0 if resting_players.empty?

      case players
      when 5
        higher_numbered = [4, 5]
        min_required = 1  # For 5 players, only 1 can rest, so require 1 of [4,5]
      when 6
        higher_numbered = [5, 6]
        min_required = 2  # For 6 players, require 2 of [5,6]
      when 7
        higher_numbered = [5, 6, 7]
        min_required = 2  # For 7 players, require 2 of [5,6,7]
      else
        higher_numbered = (players - 2..players).to_a
        min_required = 2
      end

      resting_higher_numbered = resting_players.select { |p| higher_numbered.include?(p) }

      return 0 if resting_higher_numbered.length < min_required

      bonus = resting_higher_numbered.length

      [bonus, 5].min
    end

    def calculate_sequential_break_bonus(solution)
      break_positions = {}

      (1..5).each do |player|
        solution.each_with_index do |game, game_index|
          unless game[0].include?(player) || game[1].include?(player)
            break_positions[player] = game_index + 1
            break
          end
        end
      end

      sequential_count = 0
      (1..5).each do |player|
        if break_positions[player] == player
          sequential_count += 1
        end
      end

      sequential_count * 2
    end

    def calculate_overall_fairness_score(players, games, solution, include_early_start_bonus: false)
      playing_time_metrics = calculate_playing_time_metrics(players, solution)
      serve_receive_metrics = calculate_serve_receive_metrics(players, solution)

      total_games = solution.length
      expected_games_per_player = total_games
      if players > 4
        total_breaks = total_games * (players - 4)
        expected_breaks_per_player = total_breaks.to_f / players
        expected_games_per_player = total_games - expected_breaks_per_player
      end

      max_allowed_diff = case expected_games_per_player
      when 0..3 then 1
      when 3..5 then 2
      else 2
      end
      playing_time_score = (playing_time_metrics[:diff] <= max_allowed_diff) ? 20 : [0, 20 - (playing_time_metrics[:diff] - max_allowed_diff) * 4].max
      serve_receive_score = (serve_receive_metrics[:serve_diff] <= 3 && serve_receive_metrics[:receive_diff] <= 3) ? 10 : [0, 10 - [(serve_receive_metrics[:serve_diff] - 3), (serve_receive_metrics[:receive_diff] - 3)].max * 2].max

      partnership_score = calculate_partnership_score(players, solution)
      opposition_score = calculate_opposition_score(players, solution)
      consecutive_break_penalty = calculate_consecutive_break_penalty(players, solution)

      overall_score = playing_time_score + serve_receive_score + partnership_score + opposition_score + consecutive_break_penalty

      if players == 5
        break_sequence_bonus = calculate_sequential_break_bonus(solution)
        overall_score += break_sequence_bonus
      end

      if include_early_start_bonus
        early_start_bonus = calculate_early_start_bonus(players, solution)
        overall_score += early_start_bonus
      end

      [overall_score, 100].min
    end

    def determine_fairness_status(score)
      case score
      when 100 then "PERFECT"
      when 98..99 then "EXCELLENT"
      when 95..97 then "GOOD"
      when 74..94 then "FAIR"
      else "POOR"
      end
    end


    def is_perfect_score_mathematically_possible?(players, games)
      total_games = games
      total_players = players

      total_player_games = total_games * 4

      ideal_games_per_player = total_player_games.to_f / total_players

      if (ideal_games_per_player - ideal_games_per_player.round).abs > 0.1
        return false, "Ideal games per player (#{ideal_games_per_player.round(2)}) is not achievable"
      end

      total_possible_partnerships = total_players * (total_players - 1) / 2
      total_partnership_opportunities = total_games * 2

      ideal_partnerships_per_pair = total_partnership_opportunities.to_f / total_possible_partnerships

      if (ideal_partnerships_per_pair - ideal_partnerships_per_pair.round).abs > 0.1
        return false, "Ideal partnerships per pair (#{ideal_partnerships_per_pair.round(2)}) is not achievable"
      end

      total_possible_oppositions = total_players * (total_players - 1) / 2
      total_opposition_opportunities = total_games * 4

      ideal_oppositions_per_pair = total_opposition_opportunities.to_f / total_possible_oppositions

      if (ideal_oppositions_per_pair - ideal_oppositions_per_pair.round).abs > 0.1
        return false, "Ideal oppositions per pair (#{ideal_oppositions_per_pair.round(2)}) is not achievable"
      end

      total_serve_opportunities = total_games * 2
      total_receive_opportunities = total_games * 2

      ideal_serves_per_player = total_serve_opportunities.to_f / total_players
      ideal_receives_per_player = total_receive_opportunities.to_f / total_players

      return false, "Ideal serves/receives per player is not achievable" unless serve_receive_balance_achievable?(ideal_serves_per_player, ideal_receives_per_player)

      min_games_for_fairness = [(total_players - 1) / 2, 1].max
      if games < min_games_for_fairness
        return false, "Not enough games to ensure basic fairness (min #{min_games_for_fairness} games required)"
      end

      [true, "Mathematically possible"]
    end

    def calculate_theoretical_max_score(players, games)
      is_possible, _ = is_perfect_score_mathematically_possible?(players, games)
      return 100 if is_possible

      estimate_max_score_for_impossible_configuration(players, games)
    end

    def generate_mathematical_analysis_section(players, games)
      csv_lines = []
      csv_lines << ""
      csv_lines << "Mathematical Analysis"
      is_possible, reason = is_perfect_score_mathematically_possible?(players, games)
      possibility_status = is_possible ? "POSSIBLE" : "IMPOSSIBLE"
      theoretical_max = calculate_theoretical_max_score(players, games)
      csv_lines << "Perfect Score (100),#{possibility_status},#{reason}"
      csv_lines << "Theoretical Max Score,#{theoretical_max},Estimated based on constraints"
      csv_lines
    end

    private

    def serve_receive_balance_achievable?(ideal_serves_per_player, ideal_receives_per_player)
      max_serve_diff = (ideal_serves_per_player.ceil - ideal_serves_per_player.floor).abs
      max_receive_diff = (ideal_receives_per_player.ceil - ideal_receives_per_player.floor).abs
      max_serve_diff <= 1 && max_receive_diff <= 1
    end

    def estimate_max_score_for_impossible_configuration(players, games)
      total_possible_partnerships = players * (players - 1) / 2
      total_partnership_opportunities = games * 2
      ideal_partnerships_per_pair = total_partnership_opportunities.to_f / total_possible_partnerships

      if (ideal_partnerships_per_pair - ideal_partnerships_per_pair.round).abs > 0.1
        88
      else
        95
      end
    end

    def generate_detailed_fairness_analysis(players, games, solution, include_early_start_bonus: false)
      analysis = []

      playing_time_metrics = calculate_playing_time_metrics(players, solution)
      serve_receive_metrics = calculate_serve_receive_metrics(players, solution)

      playing_time_score = (playing_time_metrics[:diff] <= 2) ? 20 : [0, 20 - (playing_time_metrics[:diff] - 2) * 4].max
      serve_receive_score = (serve_receive_metrics[:serve_diff] <= 3 && serve_receive_metrics[:receive_diff] <= 3) ? 10 : [0, 10 - [(serve_receive_metrics[:serve_diff] - 3), (serve_receive_metrics[:receive_diff] - 3)].max * 2].max

      partnership_score = calculate_partnership_score(players, solution)
      opposition_score = calculate_opposition_score(players, solution)
      calculate_consecutive_break_penalty(players, solution)

      analysis << "Detailed Fairness Analysis"
      analysis << ""

      if playing_time_score < 20
        lost_points = 20 - playing_time_score
        analysis << "Playing Time Issues (-#{lost_points} points):"
        analysis << "  • Games played range: #{playing_time_metrics[:details].split("range: ")[1].split(" (diff:")[0]}"
        analysis << "  • Difference of #{playing_time_metrics[:diff]} games between players is too large"
        analysis << ""
      end

      if partnership_score < 30
        lost_points = 30 - partnership_score
        analysis << "Partnership Issues (-#{lost_points} points):"

        partnership_counts = {}
        (1..players).each do |player|
          partnership_counts[player] = {}
          (1..players).each do |partner|
            next if player == partner
            count = solution.count { |game|
              (game[0].include?(player) && game[0].include?(partner)) ||
                (game[1].include?(player) && game[1].include?(partner))
            }
            partnership_counts[player][partner] = count
          end
        end

        missing_partnerships = []
        over_partnerships = []

        (1..players).each do |player|
          (player + 1..players).each do |partner|
            count = partnership_counts[player][partner]
            if count == 0
              missing_partnerships << "Players #{player} & #{partner}"
            elsif count > 1
              over_partnerships << "Players #{player} & #{partner} (#{count} times)"
            end
          end
        end

        if missing_partnerships.any?
          analysis << "  • Missing partnerships: #{missing_partnerships.join(", ")}"
        end

        if over_partnerships.any?
          analysis << "  • Over-represented partnerships: #{over_partnerships.join(", ")}"
        end

        total_partnerships = solution.length * 2
        total_possible_partnerships = players * (players - 1) / 2
        if total_partnerships < total_possible_partnerships
          analysis << "  • Note: Some missing partnerships are mathematically unavoidable"
        end

        analysis << ""
      end

      if opposition_score < 40
        lost_points = 40 - opposition_score
        analysis << "Opposition Issues (-#{lost_points} points):"

        opposition_counts = {}
        (1..players).each do |player|
          opposition_counts[player] = {}
          (1..players).each do |opponent|
            next if player == opponent
            count = solution.count { |game|
              (game[0].include?(player) && game[1].include?(opponent)) ||
                (game[1].include?(player) && game[0].include?(opponent))
            }
            opposition_counts[player][opponent] = count
          end
        end

        missing_oppositions = []
        over_oppositions = []
        expected_oppositions = calculate_expected_oppositions(players, solution.length)

        (1..players).each do |player|
          (player + 1..players).each do |opponent|
            count = opposition_counts[player][opponent]
            if count == 0
              missing_oppositions << "Players #{player} & #{opponent}"
            elsif count >= 4
              over_oppositions << "Players #{player} & #{opponent} (#{count} times - UNFAIR!)"
            elsif count == 3 && expected_oppositions == 2
              over_oppositions << "Players #{player} & #{opponent} (#{count} times - mathematically necessary)"
            end
          end
        end

        if missing_oppositions.any?
          analysis << "  • Missing oppositions: #{missing_oppositions.join(", ")}"
        end

        if over_oppositions.any?
          analysis << "  • Over-represented oppositions: #{over_oppositions.join(", ")}"
        end

        analysis << ""
      end

      if serve_receive_score < 10
        lost_points = 10 - serve_receive_score
        analysis << "Serve/Receive Issues (-#{lost_points} points):"
        if serve_receive_metrics[:serve_diff] > 3
          analysis << "  • Serve count difference of #{serve_receive_metrics[:serve_diff]} is too large"
        end
        if serve_receive_metrics[:receive_diff] > 3
          analysis << "  • Receive count difference of #{serve_receive_metrics[:receive_diff]} is too large"
        end
        analysis << ""
      end

      consecutive_break_penalty = calculate_consecutive_break_penalty(players, solution)
      if consecutive_break_penalty < 0
        analysis << "Consecutive Break Issues (#{consecutive_break_penalty} points):"
        (1..players).each do |player|
          consecutive_breaks = 0
          max_consecutive_for_player = 0
          break_sequence = []

          solution.each_with_index do |game, game_index|
            if !game[0].include?(player) && !game[1].include?(player)
              consecutive_breaks += 1
              break_sequence << (game_index + 1)
              max_consecutive_for_player = [max_consecutive_for_player, consecutive_breaks].max
            else
              if consecutive_breaks > 1
                analysis << "  • Player #{player} has #{consecutive_breaks} consecutive breaks in games #{break_sequence.join(", ")}"
              end
              consecutive_breaks = 0
              break_sequence = []
            end
          end

          if consecutive_breaks > 1
            analysis << "  • Player #{player} has #{consecutive_breaks} consecutive breaks in games #{break_sequence.join(", ")}"
          end
        end
        analysis << ""
      end

      if players == 5
        break_sequence_bonus = calculate_sequential_break_bonus(solution)
        if break_sequence_bonus > 0
          analysis << "Sequential Break Bonus (+#{break_sequence_bonus} points):"
          analysis << "  • Perfect sequential break pattern achieved for 5-player configuration"
          analysis << ""
        end
      end

      if include_early_start_bonus
        early_start_bonus = calculate_early_start_bonus(players, solution)
        if early_start_bonus > 0
          analysis << "Early Start Bonus (+#{early_start_bonus} points):"
          first_game = solution[0]
          first_game_players = first_game[0] + first_game[1]
          resting_players = (1..players).to_a - first_game_players
          analysis << "  • Higher-numbered players (#{resting_players.join(", ")}) resting in first game for early start"
          analysis << ""
        end
      end

      analysis << "Scoring Breakdown"
      analysis << "Playing Time Score: #{playing_time_score}/20"
      analysis << "Partnership Score: #{partnership_score}/30 (very important)"
      analysis << "Opposition Score: #{opposition_score}/40 (most important)"
      analysis << "Serve/Receive Score: #{serve_receive_score}/10 (least important)"
      analysis << "Consecutive Break Penalty: #{consecutive_break_penalty}"
      if players == 5
        analysis << "Sequential Break Bonus: +#{break_sequence_bonus}"
      end
      if include_early_start_bonus
        analysis << "Early Start Bonus: +#{early_start_bonus}"
      end
      total_score = playing_time_score + serve_receive_score + partnership_score + opposition_score + consecutive_break_penalty
      total_score += break_sequence_bonus if players == 5
      total_score += early_start_bonus if include_early_start_bonus
      analysis << "Total Score: #{total_score}/100"

      analysis
    end
  end
end
