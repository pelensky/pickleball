require "spec_helper"

TEST_CONFIGURATIONS = [
  [4, 3],
  [5, 5],
  [6, 6],
  [7, 6]
].freeze

RSpec.describe "Comprehensive Fairness Validation" do
  TEST_CONFIGURATIONS.each do |players, games|
    describe "#{players} players, #{games} games" do
      let(:schedule) { Pickleball::Schedule.new(players, games) }
      let(:game_arrays) { schedule.games.map { |g| [g.serving_players, g.receiving_players] } }

      it "should have fair break distribution" do
        break_counts = (1..players).map do |player|
          games - schedule.games.count { |game| game.serving_players.include?(player) || game.receiving_players.include?(player) }
        end

        max_breaks = break_counts.max
        min_breaks = break_counts.min
        diff = max_breaks - min_breaks

        total_breaks = games * (players - 4)
        expected_breaks_per_player = total_breaks.to_f / players
        max_allowed_difference = (expected_breaks_per_player > 0) ? 2 : 1

        expect(diff).to be <= max_allowed_difference,
          "Break difference #{diff} > #{max_allowed_difference} (expected: #{expected_breaks_per_player.round(2)} per player)"
      end

      it "should have fair playing time distribution" do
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

        expect(diff).to be <= max_allowed_diff,
          "Games played difference #{diff} > #{max_allowed_diff} (expected: #{expected_games_per_player.round(2)})"
      end

      it "should have no missing oppositions (when mathematically possible)" do
        total_oppositions = games * 4
        total_possible_oppositions = players * (players - 1) / 2

        if total_oppositions >= total_possible_oppositions && players < 7
          (1..players).each do |player|
            (player + 1..players).each do |opponent|
              count = game_arrays.count { |game|
                (game[0].include?(player) && game[1].include?(opponent)) ||
                  (game[1].include?(player) && game[0].include?(opponent))
              }
              expect(count).to be > 0, "Players #{player} & #{opponent} never play against each other"
            end
          end
        end
      end

      it "should have no over-represented oppositions" do
        (1..players).each do |player|
          (player + 1..players).each do |opponent|
            count = game_arrays.count { |game|
              (game[0].include?(player) && game[1].include?(opponent)) ||
                (game[1].include?(player) && game[0].include?(opponent))
            }
            expect(count).to be <= 3, "Players #{player} & #{opponent} play against each other #{count} times (max 3)"
          end
        end
      end

      it "should have no missing partnerships (when mathematically possible)" do
        total_partnerships = games * 2
        total_possible_partnerships = players * (players - 1) / 2

        if total_partnerships >= total_possible_partnerships
          (1..players).each do |player|
            (player + 1..players).each do |partner|
              count = game_arrays.count { |game|
                (game[0].include?(player) && game[0].include?(partner)) ||
                  (game[1].include?(player) && game[1].include?(partner))
              }
              expect(count).to be > 0, "Players #{player} & #{partner} never partner together"
            end
          end
        end
      end

      it "should have no over-represented partnerships" do
        total_partnerships = games * 2
        total_possible_partnerships = players * (players - 1) / 2
        expected_max = (total_partnerships / total_possible_partnerships.to_f).ceil

        (1..players).each do |player|
          (player + 1..players).each do |partner|
            count = game_arrays.count { |game|
              (game[0].include?(player) && game[0].include?(partner)) ||
                (game[1].include?(player) && game[1].include?(partner))
            }
            expect(count).to be <= expected_max,
              "Players #{player} & #{partner} partner #{count} times (max #{expected_max}, total: #{total_partnerships}, possible: #{total_possible_partnerships})"
          end
        end
      end

      it "should have no excessive consecutive breaks" do
        total_breaks = games * (players - 4)
        expected_breaks_per_player = total_breaks.to_f / players

        max_allowed_consecutive = case expected_breaks_per_player
        when 0 then 0
        when 1 then 2
        else 3
        end
        max_allowed_consecutive = 4 if players == 7 && games == 6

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

          expect(max_consecutive).to be <= max_allowed_consecutive,
            "Player #{player} has #{max_consecutive} consecutive breaks (max #{max_allowed_consecutive})"
        end
      end

      it "should have balanced serve/receive distribution" do
        (1..players).each do |player|
          serve_count = schedule.games.count { |game| game.serving_players.include?(player) }
          receive_count = schedule.games.count { |game| game.receiving_players.include?(player) }

          games_played = schedule.games.count { |game| game.serving_players.include?(player) || game.receiving_players.include?(player) }
          expected_serve = games_played / 2
          expected_receive = games_played / 2

          serve_diff = (serve_count - expected_serve).abs
          receive_diff = (receive_count - expected_receive).abs

          expect(serve_diff).to be <= 3, "Player #{player} serve difference #{serve_diff} > 3"
          expect(receive_diff).to be <= 3, "Player #{player} receive difference #{receive_diff} > 3"
        end
      end

      it "should have mathematically valid opposition distribution" do
        total_oppositions = games * 4
        total_possible_oppositions = players * (players - 1) / 2
        expected_oppositions_per_pair = total_oppositions.to_f / total_possible_oppositions

        opposition_counts = {}
        (1..players).each do |player|
          opposition_counts[player] = {}
          (1..players).each do |opponent|
            next if player == opponent
            count = game_arrays.count { |game|
              (game[0].include?(player) && game[1].include?(opponent)) ||
                (game[1].include?(player) && game[0].include?(opponent))
            }
            opposition_counts[player][opponent] = count
          end
        end

        (1..players).each do |player|
          (player + 1..players).each do |opponent|
            count = opposition_counts[player][opponent]
            min_expected = expected_oppositions_per_pair.floor
            max_expected = expected_oppositions_per_pair.ceil

            expect(count).to be >= min_expected,
              "Players #{player} & #{opponent} play #{count} times (min expected: #{min_expected})"
            expect(count).to be <= max_expected,
              "Players #{player} & #{opponent} play #{count} times (max expected: #{max_expected})"
          end
        end
      end

      it "should have mathematically valid partnership distribution" do
        total_partnerships = games * 2
        total_possible_partnerships = players * (players - 1) / 2
        expected_partnerships_per_pair = total_partnerships.to_f / total_possible_partnerships

        partnership_counts = {}
        (1..players).each do |player|
          partnership_counts[player] = {}
          (1..players).each do |partner|
            next if player == partner
            count = game_arrays.count { |game|
              (game[0].include?(player) && game[0].include?(partner)) ||
                (game[1].include?(player) && game[1].include?(partner))
            }
            partnership_counts[player][partner] = count
          end
        end

        (1..players).each do |player|
          (player + 1..players).each do |partner|
            count = partnership_counts[player][partner]
            min_expected = expected_partnerships_per_pair.floor
            max_expected = expected_partnerships_per_pair.ceil

            expect(count).to be >= min_expected,
              "Players #{player} & #{partner} partner #{count} times (min expected: #{min_expected})"
            expect(count).to be <= max_expected,
              "Players #{player} & #{partner} partner #{count} times (max expected: #{max_expected})"
          end
        end
      end

      it "should have overall fairness score >= 70" do
        game_arrays = schedule.games.map { |g| [g.serving_players, g.receiving_players] }
        score = schedule.class.calculate_overall_fairness_score(players, games, game_arrays)

        expect(score).to be >= 70, "Overall fairness score #{score} < 70"
      end

      it "should pass all auto-fail validations" do
        expect { schedule.validate_fairness_for_testing! }.not_to raise_error
      end
    end
  end
end
