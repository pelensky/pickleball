require "spec_helper"

RSpec.describe Pickleball::Game do
  let(:game) { described_class.new(1, [1, 2], [3, 4]) }

  describe "#initialize" do
    it "sets game number" do
      expect(game.game_number).to eq(1)
    end

    it "sets serving team" do
      expect(game.serving_team).to eq([1, 2])
    end

    it "sets receiving team" do
      expect(game.receiving_team).to eq([3, 4])
    end
  end

  describe "#serving_players" do
    it "returns serving team" do
      expect(game.serving_players).to eq([1, 2])
    end
  end

  describe "#receiving_players" do
    it "returns receiving team" do
      expect(game.receiving_players).to eq([3, 4])
    end
  end

  describe "#all_players" do
    it "returns all players" do
      expect(game.all_players).to eq([1, 2, 3, 4])
    end
  end

  describe "#player_position" do
    it "returns 'Serving' for serving players" do
      expect(game.player_position(1)).to eq("Serving")
      expect(game.player_position(2)).to eq("Serving")
    end

    it "returns 'Receiving' for receiving players" do
      expect(game.player_position(3)).to eq("Receiving")
      expect(game.player_position(4)).to eq("Receiving")
    end
  end
end
