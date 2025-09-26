require "spec_helper"

RSpec.describe Pickleball::PlayerStatsCalculator do
  let(:games) do
    [
      double("Game", serving_players: [1, 2], receiving_players: [3, 4]),
      double("Game", serving_players: [1, 3], receiving_players: [2, 4]),
      double("Game", serving_players: [1, 4], receiving_players: [2, 3])
    ]
  end

  describe ".calculate" do
    it "creates correct number of players" do
      players = described_class.calculate(games, 4)

      expect(players.length).to eq(4)
      expect(players.map(&:id)).to eq([1, 2, 3, 4])
    end

    it "calculates serve counts correctly" do
      players = described_class.calculate(games, 4)

      player1 = players.find { |p| p.id == 1 }
      player2 = players.find { |p| p.id == 2 }
      player3 = players.find { |p| p.id == 3 }
      player4 = players.find { |p| p.id == 4 }

      expect(player1.serve_count).to eq(3)  # Serves in all 3 games
      expect(player2.serve_count).to eq(1)  # Serves in game 1
      expect(player3.serve_count).to eq(1)  # Serves in game 2
      expect(player4.serve_count).to eq(1)  # Serves in game 3
    end

    it "calculates receive counts correctly" do
      players = described_class.calculate(games, 4)

      player1 = players.find { |p| p.id == 1 }
      player2 = players.find { |p| p.id == 2 }
      player3 = players.find { |p| p.id == 3 }
      player4 = players.find { |p| p.id == 4 }

      expect(player1.receive_count).to eq(0)  # Never receives
      expect(player2.receive_count).to eq(2)  # Receives in games 2 and 3
      expect(player3.receive_count).to eq(2)  # Receives in games 1 and 3
      expect(player4.receive_count).to eq(2)  # Receives in games 1 and 2
    end

    it "calculates partnerships correctly" do
      players = described_class.calculate(games, 4)

      player1 = players.find { |p| p.id == 1 }
      player2 = players.find { |p| p.id == 2 }
      player3 = players.find { |p| p.id == 3 }
      player4 = players.find { |p| p.id == 4 }

      expect(player1.partners.keys).to contain_exactly(2, 3, 4)
      expect(player2.partners.keys).to contain_exactly(1, 3, 4)
      expect(player3.partners.keys).to contain_exactly(1, 2, 4)
      expect(player4.partners.keys).to contain_exactly(1, 2, 3)
    end

    it "calculates opponents correctly" do
      players = described_class.calculate(games, 4)

      player1 = players.find { |p| p.id == 1 }
      player2 = players.find { |p| p.id == 2 }
      player3 = players.find { |p| p.id == 3 }
      player4 = players.find { |p| p.id == 4 }

      expect(player1.opponents.keys).to contain_exactly(3, 4, 2)
      expect(player2.opponents.keys).to contain_exactly(3, 4, 1)
      expect(player3.opponents.keys).to contain_exactly(1, 2, 4)
      expect(player4.opponents.keys).to contain_exactly(1, 2, 3)
    end

    it "handles empty games array" do
      players = described_class.calculate([], 4)

      expect(players.length).to eq(4)
      players.each do |player|
        expect(player.serve_count).to eq(0)
        expect(player.receive_count).to eq(0)
        expect(player.partners).to be_empty
        expect(player.opponents).to be_empty
      end
    end

    it "handles single game" do
      single_game = [double("Game", serving_players: [1, 2], receiving_players: [3, 4])]
      players = described_class.calculate(single_game, 4)

      player1 = players.find { |p| p.id == 1 }
      player2 = players.find { |p| p.id == 2 }
      player3 = players.find { |p| p.id == 3 }
      player4 = players.find { |p| p.id == 4 }

      expect(player1.serve_count).to eq(1)
      expect(player2.serve_count).to eq(1)
      expect(player3.serve_count).to eq(0)
      expect(player4.serve_count).to eq(0)

      expect(player1.receive_count).to eq(0)
      expect(player2.receive_count).to eq(0)
      expect(player3.receive_count).to eq(1)
      expect(player4.receive_count).to eq(1)
    end

    it "handles games with different player counts" do
      games_5_players = [
        double("Game", serving_players: [1, 2], receiving_players: [3, 4]),
        double("Game", serving_players: [1, 3], receiving_players: [2, 5])
      ]

      players = described_class.calculate(games_5_players, 5)

      expect(players.length).to eq(5)
      expect(players.map(&:id)).to eq([1, 2, 3, 4, 5])
    end

    it "does not add self as partner" do
      players = described_class.calculate(games, 4)

      players.each do |player|
        expect(player.partners.keys).not_to include(player.id)
      end
    end

    it "creates Player objects" do
      players = described_class.calculate(games, 4)

      players.each do |player|
        expect(player).to be_a(Pickleball::Player)
      end
    end
  end
end
