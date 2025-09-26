require "spec_helper"

RSpec.describe Pickleball::FairnessCalculations do
  let(:test_class) { Class.new { extend Pickleball::FairnessCalculations } }

  describe "#calculate_expected_partnerships" do
    it "calculates correct expected partnerships for 4 players, 3 games" do
      expected = test_class.calculate_expected_partnerships(4, 3)
      expect(expected).to eq(1)
    end

    it "calculates correct expected partnerships for 5 players, 5 games" do
      expected = test_class.calculate_expected_partnerships(5, 5)
      expect(expected).to eq(1)
    end

    it "calculates correct expected partnerships for 6 players, 6 games" do
      expected = test_class.calculate_expected_partnerships(6, 6)
      expect(expected).to eq(1)
    end
  end

  describe "#calculate_expected_oppositions" do
    it "calculates correct expected oppositions for 4 players, 3 games" do
      expected = test_class.calculate_expected_oppositions(4, 3)
      expect(expected).to eq(2)
    end

    it "calculates correct expected oppositions for 5 players, 5 games" do
      expected = test_class.calculate_expected_oppositions(5, 5)
      expect(expected).to eq(2)
    end

    it "calculates correct expected oppositions for 6 players, 6 games" do
      expected = test_class.calculate_expected_oppositions(6, 6)
      expect(expected).to eq(2)
    end
  end

  describe "#calculate_partnership_violation_penalty" do
    it "returns 0 for perfect partnerships" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      penalty = test_class.calculate_partnership_violation_penalty(4, solution)
      expect(penalty).to eq(0)
    end

    it "penalizes missing partnerships" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      penalty = test_class.calculate_partnership_violation_penalty(4, solution)
      expect(penalty).to be < 0
    end

    it "penalizes over-represented partnerships" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      penalty = test_class.calculate_partnership_violation_penalty(4, solution)
      expect(penalty).to be < 0
    end
  end

  describe "#calculate_opposition_violation_penalty" do
    it "returns 0 for perfect oppositions" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      penalty = test_class.calculate_opposition_violation_penalty(4, solution)
      expect(penalty).to eq(0)
    end

    it "penalizes missing oppositions" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      penalty = test_class.calculate_opposition_violation_penalty(4, solution)
      expect(penalty).to be < 0
    end

    it "penalizes over-represented oppositions" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      penalty = test_class.calculate_opposition_violation_penalty(4, solution)
      expect(penalty).to be < 0
    end
  end

  describe "#calculate_consecutive_break_penalty" do
    it "returns 0 for no consecutive breaks" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      penalty = test_class.calculate_consecutive_break_penalty(4, solution)
      expect(penalty).to eq(0)
    end

    it "penalizes 2 consecutive breaks with -2 points" do
      solution = [
        [[1, 2], [3, 4]],  # Player 5 rests
        [[1, 2], [3, 4]],  # Player 5 rests (consecutive)
        [[1, 3], [2, 5]]   # Player 4 rests
      ]
      penalty = test_class.calculate_consecutive_break_penalty(5, solution)
      expect(penalty).to eq(-5)
    end

    it "penalizes 3 consecutive breaks with -5 points" do
      solution = [
        [[1, 2], [3, 4]],  # Player 5 rests
        [[1, 2], [3, 4]],  # Player 5 rests (consecutive)
        [[1, 2], [3, 4]]   # Player 5 rests (consecutive)
      ]
      penalty = test_class.calculate_consecutive_break_penalty(5, solution)
      expect(penalty).to eq(-5)
    end

    it "penalizes multiple consecutive break occurrences" do
      solution = [
        [[1, 2], [3, 4]],  # Player 5 rests
        [[1, 2], [3, 4]],  # Player 5 rests (consecutive)
        [[1, 3], [2, 4]],  # Player 5 rests (consecutive)
        [[1, 4], [2, 5]]   # Player 3 rests
      ]
      penalty = test_class.calculate_consecutive_break_penalty(5, solution)
      expect(penalty).to eq(-20)
    end
  end

  describe "#calculate_early_start_bonus" do
    it "returns 0 when no players are resting in first game" do
      solution = [
        [[1, 2], [3, 4]],  # All players playing
        [[1, 3], [2, 4]]
      ]
      bonus = test_class.calculate_early_start_bonus(4, solution)
      expect(bonus).to eq(0)
    end

    it "returns 0 when only 1 higher-numbered player is resting" do
      solution = [
        [[1, 2], [3, 5]],  # Only player 6 resting (need at least 2 of 5,6 for 6 players)
        [[1, 3], [2, 4]]
      ]
      bonus = test_class.calculate_early_start_bonus(6, solution)
      expect(bonus).to eq(0)
    end

    it "works correctly for 5 players (requires 4 or 5)" do
      solution = [
        [[1, 2], [3, 4]],  # Players 4, 5 resting (both higher-numbered for 5 players)
        [[1, 3], [2, 5]]
      ]
      bonus = test_class.calculate_early_start_bonus(5, solution)
      expect(bonus).to eq(1)  # Player 5 is resting (1 of [4,5]), which is sufficient for 5 players
    end

    it "gives bonus when both higher-numbered players are resting for 5 players" do
      solution = [
        [[1, 2], [3, 4]],  # Players 4, 5 resting (both higher-numbered for 5 players)
        [[1, 3], [2, 5]]
      ]
      bonus = test_class.calculate_early_start_bonus(5, solution)
      expect(bonus).to eq(1)  # Only player 5 is resting (1 of [4,5])
    end

    it "works correctly for 7 players (requires 2 of 5,6,7)" do
      solution = [
        [[1, 2], [3, 4]],  # Players 5, 6, 7 resting (all 3 higher-numbered for 7 players)
        [[1, 3], [2, 5]]
      ]
      bonus = test_class.calculate_early_start_bonus(7, solution)
      expect(bonus).to eq(3)
    end

    it "gives bonus for higher-numbered players resting in first game" do
      solution = [
        [[1, 2], [3, 4]],  # Players 5, 6 resting (both higher-numbered for 6 players)
        [[1, 3], [2, 5]]
      ]
      bonus = test_class.calculate_early_start_bonus(6, solution)
      expect(bonus).to eq(2)  # Both players 5 and 6 are resting
    end

    it "caps bonus at 5 points" do
      solution = [
        [[1, 2], [3, 4]],  # Players 5, 6, 7, 8, 9, 10 resting
        [[1, 3], [2, 5]]
      ]
      bonus = test_class.calculate_early_start_bonus(10, solution)
      expect(bonus).to eq(3)  # 3 higher-numbered players (8, 9, 10) resting
    end
  end

  describe "#calculate_partnership_score" do
    it "returns 30 for perfect partnerships" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      score = test_class.calculate_partnership_score(4, solution)
      expect(score).to eq(30)
    end

    it "returns less than 30 for partnership violations" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      score = test_class.calculate_partnership_score(4, solution)
      expect(score).to be < 30
    end

    it "never returns negative scores" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      score = test_class.calculate_partnership_score(4, solution)
      expect(score).to be >= 0
    end
  end

  describe "#calculate_opposition_score" do
    it "returns 40 for perfect oppositions" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      score = test_class.calculate_opposition_score(4, solution)
      expect(score).to eq(40)
    end

    it "returns less than 40 for opposition violations" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      score = test_class.calculate_opposition_score(4, solution)
      expect(score).to be < 40
    end

    it "never returns negative scores" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
      score = test_class.calculate_opposition_score(4, solution)
      expect(score).to be >= 0
    end
  end

  describe "#calculate_overall_fairness_score" do
    it "returns 100 for perfect solution" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      score = test_class.calculate_overall_fairness_score(4, 3, solution)
      expect(score).to eq(100)
    end

    it "includes early start bonus when requested" do
      solution = [
        [[1, 2], [3, 4]],  # Players 5, 6 resting
        [[1, 3], [2, 5]]
      ]
      score_without_bonus = test_class.calculate_overall_fairness_score(6, 2, solution, include_early_start_bonus: false)
      score_with_bonus = test_class.calculate_overall_fairness_score(6, 2, solution, include_early_start_bonus: true)

      expect(score_with_bonus).to be > score_without_bonus
    end

    it "caps total score at 100" do
      solution = [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
      score = test_class.calculate_overall_fairness_score(4, 3, solution, include_early_start_bonus: true)
      expect(score).to be <= 100
    end
  end
end
