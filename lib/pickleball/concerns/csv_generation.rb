require_relative "fairness_calculations"

module Pickleball
  module CSVGeneration
    extend FairnessCalculations

    def generate_score_sheet_section(players, games)
      csv_lines = []
      csv_lines << "#{players} Player #{games} Games"
      csv_lines << ""
      csv_lines
    end

    def generate_game_rotation_section(players, solution)
      csv_lines = []
      csv_lines << "Game Rotation"
      max_resting = calculate_max_resting_for_solution(players, solution)

      resting_headers = (1..max_resting).map { "Resting" }.join(",")
      csv_lines << "Game,Serving,Serving,Receiving,Receiving,#{resting_headers}"

      solution.each_with_index do |game, index|
        serving_team, receiving_team = game
        all_players_in_game = serving_team + receiving_team
        resting_players = (1..players).to_a - all_players_in_game

        padding_needed = [0, max_resting - resting_players.length].max
        resting_cells = resting_players + ([""] * padding_needed)
        resting_str = resting_cells.join(",")

        csv_lines << "#{index + 1},#{serving_team[0]},#{serving_team[1]},#{receiving_team[0]},#{receiving_team[1]},#{resting_str}"
      end
      csv_lines << ""
      csv_lines
    end

    def generate_player_positions_section(players, games, solution)
      csv_lines = []
      csv_lines << "Player Positions by Game"
      csv_lines << "Player," + (1..games).map { |g| "Game #{g}" }.join(",")
      (1..players).each do |player|
        positions = []
        solution.each do |game|
          serving_team, receiving_team = game
          positions << if serving_team.include?(player)
            "Serving"
          elsif receiving_team.include?(player)
            "Receiving"
          else
            "Break"
          end
        end
        csv_lines << "#{player}," + positions.join(",")
      end
      csv_lines << ""
      csv_lines
    end

    def generate_serve_receive_count_section(players, solution)
      csv_lines = []
      csv_lines << "Serve/Receive Count"
      csv_lines << "Player,Serve Count,Receive Count"
      (1..players).each do |player|
        serve_count = solution.count { |game| game[0].include?(player) }
        receive_count = solution.count { |game| game[1].include?(player) }
        csv_lines << "#{player},#{serve_count},#{receive_count}"
      end
      csv_lines << ""
      csv_lines
    end

    def generate_partnership_breakdown_section(players, solution)
      csv_lines = []
      csv_lines << "Partnership Breakdown"
      header = "Player," + (1..players).map { |p| "Partners with #{p}" }.join(",")
      csv_lines << header
      (1..players).each do |player|
        partnerships = []
        (1..players).each do |partner|
          if player == partner
            partnerships << "-"
          else
            count = solution.count { |game|
              (game[0].include?(player) && game[0].include?(partner)) ||
                (game[1].include?(player) && game[1].include?(partner))
            }
            partnerships << count.to_s
          end
        end
        csv_lines << "#{player}," + partnerships.join(",")
      end
      csv_lines << ""
      csv_lines
    end

    def generate_opposition_breakdown_section(players, solution)
      csv_lines = []
      csv_lines << "Opposition Breakdown"
      header = "Player," + (1..players).map { |p| "Plays against #{p}" }.join(",")
      csv_lines << header
      (1..players).each do |player|
        oppositions = []
        (1..players).each do |opponent|
          if player == opponent
            oppositions << "-"
          else
            count = solution.count { |game|
              (game[0].include?(player) && game[1].include?(opponent)) ||
                (game[1].include?(player) && game[0].include?(opponent))
            }
            oppositions << count.to_s
          end
        end
        csv_lines << "#{player}," + oppositions.join(",")
      end
      csv_lines << ""
      csv_lines
    end

    def generate_break_count_section(players, solution)
      csv_lines = []
      csv_lines << "Break Count"
      csv_lines << "Player,Break Count"
      (1..players).each do |player|
        break_count = solution.count { |game|
          !game[0].include?(player) && !game[1].include?(player)
        }
        csv_lines << "#{player},#{break_count}"
      end
      csv_lines << ""
      csv_lines
    end

    def calculate_max_resting_for_solution(players, solution)
      (1..players).map do |player|
        solution.count { |game|
          serving_team, receiving_team = game
          all_players_in_game = serving_team + receiving_team
          !all_players_in_game.include?(player)
        }
      end.max
    end

    def generate_detailed_fairness_analysis_section(players, games, solution, include_early_start_bonus: false)
      generate_detailed_fairness_analysis(players, games, solution, include_early_start_bonus: include_early_start_bonus)
    end

    def generate_csv_from_solution(players, games, solution, include_early_start_bonus: false)
      csv_lines = []

      csv_lines += generate_score_sheet_section(players, games)
      csv_lines += generate_game_rotation_section(players, solution)
      csv_lines += generate_player_positions_section(players, games, solution)
      csv_lines += generate_serve_receive_count_section(players, solution)
      csv_lines += generate_partnership_breakdown_section(players, solution)
      csv_lines += generate_opposition_breakdown_section(players, solution)
      csv_lines += generate_break_count_section(players, solution)
      csv_lines += generate_detailed_fairness_analysis_section(players, games, solution, include_early_start_bonus: include_early_start_bonus)

      csv_lines.join("\n")
    end
  end
end
