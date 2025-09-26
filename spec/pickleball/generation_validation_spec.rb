require "spec_helper"

RSpec.describe "Generation Validation" do
  describe "Instant Failure Prevention" do
    it "should never generate solutions with unfair break distribution" do
      [4, 5, 6, 7].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6
          next if players == 7 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          break_counts = schedule.players.map { |p| p.break_count(games) }
          max_diff = break_counts.max - break_counts.min

          expect(max_diff).to be <= 2, "Players: #{players}, Games: #{games} - Break difference #{max_diff} > 2"
        end
      end
    end

    it "should generate solutions with good opposition coverage" do
      [4, 5, 6].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          game_arrays = schedule.games.map { |g| [g.serving_players, g.receiving_players] }
          score = Pickleball::Schedule.calculate_overall_fairness_score(players, games, game_arrays)

          expect(score).to be >= 80, "Solution should have good fairness score (got #{score})"
        end
      end
    end

    it "should never generate solutions with over-represented oppositions" do
      [4, 5, 6, 7].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6
          next if players == 7 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          game_arrays = schedule.games.map { |g| [g.serving_players, g.receiving_players] }

          (1..players).each do |player|
            (player + 1..players).each do |opponent|
              count = game_arrays.count { |game|
                (game[0].include?(player) && game[1].include?(opponent)) ||
                  (game[1].include?(player) && game[0].include?(opponent))
              }
              expect(count).to be <= 3, "Players #{player} & #{opponent} play #{count} times (max 3)"
            end
          end
        end
      end
    end

    it "should never generate solutions with excessive consecutive breaks" do
      [4, 5, 6, 7].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6
          next if players == 7 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          max_allowed = (players == 7 && games == 6) ? 4 : 3

          (1..players).each do |player|
            consecutive_breaks = 0
            max_consecutive = 0

            schedule.games.each do |game|
              if !game.serving_players.include?(player) && !game.receiving_players.include?(player)
                consecutive_breaks += 1
                max_consecutive = [max_consecutive, consecutive_breaks].max
              else
                consecutive_breaks = 0
              end
            end

            expect(max_consecutive).to be <= max_allowed, "Player #{player} has #{max_consecutive} consecutive breaks (max #{max_allowed})"
          end
        end
      end
    end

    it "should never generate solutions with unfair playing time distribution" do
      [4, 5, 6, 7].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6
          next if players == 7 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          games_played = (1..players).map do |player|
            schedule.games.count { |game| game.serving_players.include?(player) || game.receiving_players.include?(player) }
          end

          diff = games_played.max - games_played.min

          total_breaks = games * (players - 4)
          expected_breaks_per_player = total_breaks.to_f / players
          expected_games_per_player = games - expected_breaks_per_player

          max_allowed_diff = case expected_games_per_player
          when 0..3 then 1
          when 3..5 then 2
          else 2
          end

          expect(diff).to be <= max_allowed_diff, "Players: #{players}, Games: #{games} - Games played difference #{diff} > #{max_allowed_diff} (expected: #{expected_games_per_player.round(2)})"
        end
      end
    end

    it "should generate solutions with good partnership coverage" do
      [4, 5, 6].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          game_arrays = schedule.games.map { |g| [g.serving_players, g.receiving_players] }
          score = Pickleball::Schedule.calculate_overall_fairness_score(players, games, game_arrays)

          expect(score).to be >= 80, "Solution should have good fairness score (got #{score})"
        end
      end
    end

    it "should never generate solutions with over-represented partnerships" do
      [4, 5, 6, 7].each do |players|
        [3, 5, 6].each do |games|
          next if players == 4 && games != 3
          next if players == 5 && games != 5
          next if players == 6 && games != 6
          next if players == 7 && games != 6

          schedule = Pickleball::Schedule.new(players, games)
          game_arrays = schedule.games.map { |g| [g.serving_players, g.receiving_players] }

          total_partnerships = games * 2
          total_possible_partnerships = players * (players - 1) / 2

          expected_max = (total_partnerships / total_possible_partnerships.to_f).ceil

          (1..players).each do |player|
            (player + 1..players).each do |partner|
              count = game_arrays.count { |game|
                (game[0].include?(player) && game[0].include?(partner)) ||
                  (game[1].include?(player) && game[1].include?(partner))
              }
              expect(count).to be <= expected_max, "Players #{player} & #{partner} partner #{count} times (max #{expected_max}, total partnerships: #{total_partnerships}, possible: #{total_possible_partnerships})"
            end
          end
        end
      end
    end
  end
end
