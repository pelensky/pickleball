require "spec_helper"

RSpec.describe Pickleball::TournamentOptimizer do
  let(:optimizer) { described_class.new }

  describe "#optimize" do
    context "with cached solution" do
      before do
        allow(Pickleball::Cache).to receive(:get).with(4, 3).and_return({
          solution: [[[1, 2], [3, 4]], [[1, 3], [2, 4]], [[1, 4], [2, 3]]],
          score: 100
        })
        allow(Pickleball::ConsoleOutput).to receive(:cache_loaded)
      end

      it "returns cached solution immediately" do
        result = optimizer.optimize(4, 3)

        expect(result).to eq([[[1, 2], [3, 4]], [[1, 3], [2, 4]], [[1, 4], [2, 3]]])
        expect(Pickleball::ConsoleOutput).to have_received(:cache_loaded).with(100)
      end
    end

    context "without cached solution" do
      before do
        allow(Pickleball::Cache).to receive(:get).with(4, 3).and_return(nil)
        allow(Pickleball::Cache).to receive(:set)
        allow(Pickleball::ConsoleOutput).to receive(:perfect_solution_found)
        allow(Pickleball::ConsoleOutput).to receive(:progress_update)
        allow(Pickleball::ConsoleOutput).to receive(:new_best_score_found)
      end

      it "generates and caches perfect solution" do
        result = optimizer.optimize(4, 3, 1)

        expect(result).to be_an(Array)
        expect(result.length).to eq(3)
        expect(Pickleball::Cache).to have_received(:set)
      end
    end

    context "with different player counts" do
      it "uses appropriate max iterations for 7 players" do
        allow(Pickleball::Cache).to receive(:get).and_return(nil)
        allow(Pickleball::Cache).to receive(:set)
        allow(Pickleball::ConsoleOutput).to receive(:progress_update)
        allow(Pickleball::ConsoleOutput).to receive(:new_best_score_found)
        allow(Pickleball::ConsoleOutput).to receive(:best_solution_found)

        optimizer.optimize(7, 6, 5)

        expect(Pickleball::ConsoleOutput).to have_received(:progress_update).at_least(:once)
      end
    end
  end

  describe "#generate_all_partnerships" do
    it "generates all possible partnerships for 4 players" do
      partnerships = optimizer.send(:generate_all_partnerships, 4)

      expect(partnerships).to contain_exactly(
        [1, 2], [1, 3], [1, 4],
        [2, 3], [2, 4],
        [3, 4]
      )
    end

    it "generates all possible partnerships for 5 players" do
      partnerships = optimizer.send(:generate_all_partnerships, 5)

      expect(partnerships).to contain_exactly(
        [1, 2], [1, 3], [1, 4], [1, 5],
        [2, 3], [2, 4], [2, 5],
        [3, 4], [3, 5],
        [4, 5]
      )
    end
  end

  describe "#solve_with_opposition_first_approach" do
    let(:partnerships) { [[1, 2], [1, 3], [1, 4], [2, 3], [2, 4], [3, 4]] }

    before do
      allow(Pickleball::ConsoleOutput).to receive(:progress_update)
      allow(Pickleball::ConsoleOutput).to receive(:new_best_score_found)
    end

    it "generates valid solution structure" do
      result = optimizer.send(:solve_with_opposition_first_approach, partnerships, 4, 3)

      expect(result).to be_an(Array)
      expect(result.length).to eq(3)
      result.each do |game|
        expect(game).to be_an(Array)
        expect(game.length).to eq(2)
      end
    end
  end

  describe "#generate_opposition_first_solution" do
    let(:partnerships) { [[1, 2], [1, 3], [1, 4], [2, 3], [2, 4], [3, 4]] }

    it "generates solution with correct number of games" do
      result = optimizer.send(:generate_opposition_first_solution, partnerships, 4, 3, 0)

      expect(result.length).to eq(3)
    end

    it "generates valid game structure" do
      result = optimizer.send(:generate_opposition_first_solution, partnerships, 4, 3, 0)

      result.each do |game|
        expect(game).to be_an(Array)
        expect(game.length).to eq(2)
        serving_team, receiving_team = game
        expect(serving_team).to be_an(Array)
        expect(receiving_team).to be_an(Array)
      end
    end
  end

  describe "#calculate_opposition_fairness_score" do
    let(:opposition_counts) { Hash.new { |h, k| h[k] = Hash.new(0) } }

    it "returns high score for valid 4-player pairing" do
      partnership1 = [1, 2]
      partnership2 = [3, 4]

      score = optimizer.send(:calculate_opposition_fairness_score, partnership1, partnership2, opposition_counts, 0)

      expect(score).to be > 100
    end

    it "returns low score for invalid pairing with shared players" do
      partnership1 = [1, 2]
      partnership2 = [2, 3]

      score = optimizer.send(:calculate_opposition_fairness_score, partnership1, partnership2, opposition_counts, 0)

      expect(score).to eq(-1000)
    end
  end

  describe "#update_opposition_counts" do
    let(:opposition_counts) { Hash.new { |h, k| h[k] = Hash.new(0) } }

    it "updates opposition counts for two partnerships" do
      game_partnerships = [[1, 2], [3, 4]]

      optimizer.send(:update_opposition_counts, game_partnerships, opposition_counts)

      expect(opposition_counts[1][3]).to eq(1)
      expect(opposition_counts[1][4]).to eq(1)
      expect(opposition_counts[2][3]).to eq(1)
      expect(opposition_counts[2][4]).to eq(1)
      expect(opposition_counts[3][1]).to eq(1)
      expect(opposition_counts[3][2]).to eq(1)
      expect(opposition_counts[4][1]).to eq(1)
      expect(opposition_counts[4][2]).to eq(1)
    end

    it "does nothing for single partnership" do
      game_partnerships = [[1, 2]]

      optimizer.send(:update_opposition_counts, game_partnerships, opposition_counts)

      expect(opposition_counts).to be_empty
    end
  end

  describe "validation methods" do
    let(:valid_solution) do
      [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
    end

    let(:invalid_solution_missing_oppositions) do
      [
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]],
        [[1, 2], [3, 4]]
      ]
    end

    describe "#validate_missing_oppositions!" do
      it "passes for valid solution" do
        expect {
          optimizer.send(:validate_missing_oppositions!, valid_solution, 4)
        }.not_to raise_error
      end

      it "raises error for solution with missing oppositions" do
        expect {
          optimizer.send(:validate_missing_oppositions!, invalid_solution_missing_oppositions, 4)
        }.to raise_error(/AUTO-FAIL: Missing oppositions/)
      end
    end

    describe "#validate_over_represented_oppositions!" do
      let(:over_represented_solution) do
        [
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]]
        ]
      end

      it "passes for valid solution" do
        expect {
          optimizer.send(:validate_over_represented_oppositions!, valid_solution, 4)
        }.not_to raise_error
      end

      it "raises error for over-represented oppositions" do
        expect {
          optimizer.send(:validate_over_represented_oppositions!, over_represented_solution, 4)
        }.to raise_error(/AUTO-FAIL: Over-represented opposition/)
      end
    end

    describe "#validate_unfair_playing_time!" do
      let(:unfair_playing_time_solution) do
        [
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]]
        ]
      end

      it "passes for fair playing time" do
        expect {
          optimizer.send(:validate_unfair_playing_time!, valid_solution, 4, 3)
        }.not_to raise_error
      end
    end

    describe "#validate_over_represented_partnerships!" do
      let(:over_partnership_solution) do
        [
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]]
        ]
      end

      it "raises error for over-represented partnerships" do
        expect {
          optimizer.send(:validate_over_represented_partnerships!, over_partnership_solution, 4)
        }.to raise_error(/AUTO-FAIL: Over-represented partnership/)
      end
    end

    describe "#validate_excessive_consecutive_breaks!" do
      let(:excessive_breaks_solution) do
        [
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]]
        ]
      end

      it "returns early for 4 or fewer players" do
        expect {
          optimizer.send(:validate_excessive_consecutive_breaks!, excessive_breaks_solution, 4)
        }.not_to raise_error
      end

      it "raises error for excessive consecutive breaks with 5+ players" do
        solution_5_players = [
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]]
        ]
        expect {
          optimizer.send(:validate_excessive_consecutive_breaks!, solution_5_players, 5)
        }.to raise_error(/AUTO-FAIL: Excessive consecutive breaks/)
      end
    end

    describe "#validate_unfair_break_distribution!" do
      let(:unfair_break_solution) do
        [
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]],
          [[1, 2], [3, 4]]
        ]
      end

      it "returns early for 4 or fewer players" do
        expect {
          optimizer.send(:validate_unfair_break_distribution!, unfair_break_solution, 4)
        }.not_to raise_error
      end
    end
  end

  describe "#evaluate_solution" do
    let(:solution) do
      [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
    end

    it "returns score for valid solution" do
      score = optimizer.send(:evaluate_solution, solution, 4, 3)

      expect(score).to be_a(Numeric)
      expect(score).to be >= 0
      expect(score).to be <= 100
    end

    it "returns 0 for empty solution" do
      score = optimizer.send(:evaluate_solution, [], 4, 3)

      expect(score).to eq(0)
    end
  end
end
