require "spec_helper"

RSpec.describe Pickleball::GameFactory do
  describe ".create_from_solution" do
    let(:solution) do
      [
        [[1, 2], [3, 4]],
        [[1, 3], [2, 4]],
        [[1, 4], [2, 3]]
      ]
    end

    it "creates correct number of games" do
      games = described_class.create_from_solution(solution)

      expect(games.length).to eq(3)
    end

    it "creates games with correct game numbers" do
      games = described_class.create_from_solution(solution)

      expect(games[0].game_number).to eq(1)
      expect(games[1].game_number).to eq(2)
      expect(games[2].game_number).to eq(3)
    end

    it "creates games with correct serving and receiving teams" do
      games = described_class.create_from_solution(solution)

      expect(games[0].serving_players).to eq([1, 2])
      expect(games[0].receiving_players).to eq([3, 4])
      expect(games[1].serving_players).to eq([1, 3])
      expect(games[1].receiving_players).to eq([2, 4])
      expect(games[2].serving_players).to eq([1, 4])
      expect(games[2].receiving_players).to eq([2, 3])
    end

    it "creates Game objects" do
      games = described_class.create_from_solution(solution)

      games.each do |game|
        expect(game).to be_a(Pickleball::Game)
      end
    end

    it "handles empty solution" do
      games = described_class.create_from_solution([])

      expect(games).to eq([])
    end

    it "handles single game solution" do
      single_game_solution = [[[1, 2], [3, 4]]]
      games = described_class.create_from_solution(single_game_solution)

      expect(games.length).to eq(1)
      expect(games[0].game_number).to eq(1)
      expect(games[0].serving_players).to eq([1, 2])
      expect(games[0].receiving_players).to eq([3, 4])
    end
  end

end
