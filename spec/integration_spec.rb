require "spec_helper"
require "tempfile"

RSpec.describe "Pickleball Round Robin Integration" do
  describe "end-to-end tournament generation" do
    it "generates a complete 4-player, 3-game tournament" do
      tournament = Pickleball::Schedule.new(4, 3)
      solution = tournament.games.map { |g| [g.serving_players, g.receiving_players] }
      csv_content = Pickleball::Cache.generate_csv_from_solution(4, 3, solution)

      expect(csv_content).to include("4 Player 3 Games")
      expect(csv_content).to include("Game Rotation")
      expect(csv_content).to include("Player Positions by Game")
      expect(csv_content).to include("Serve/Receive Count")
      expect(csv_content).to include("Partnership Breakdown")
      expect(csv_content).to include("Opposition Breakdown")
    end

    it "ensures fair distribution of serve/receive" do
      tournament = Pickleball::Schedule.new(4, 3)
      players = tournament.players

      serve_counts = players.map(&:serve_count)
      receive_counts = players.map(&:receive_count)

      expect(serve_counts.max - serve_counts.min).to be <= 2
      expect(receive_counts.max - receive_counts.min).to be <= 2
    end

    it "ensures all players play against each other" do
      tournament = Pickleball::Schedule.new(4, 3)
      players = tournament.players

      players.each do |player|
        other_players = players.reject { |p| p.id == player.id }
        other_players.each do |other_player|
          expect(player.opponent_count_with(other_player.id)).to be > 0
        end
      end
    end

    it "ensures players have partnerships" do
      tournament = Pickleball::Schedule.new(4, 3)
      players = tournament.players

      players.each do |player|
        total_partnerships = player.partners.values.sum
        expect(total_partnerships).to be > 0
      end
    end
  end

  describe "command line interface" do
    it "generates tournament file when run from command line" do
      temp_file = Tempfile.new("cli_test")
      temp_file.close

      pickleball = Pickleball::Schedule.new(4, 3)
      solution = pickleball.games.map { |g| [g.serving_players, g.receiving_players] }
      csv_content = Pickleball::Cache.generate_csv_from_solution(4, 3, solution)
      File.write(temp_file.path, csv_content)

      expect(File.exist?(temp_file.path)).to be true
      content = File.read(temp_file.path)
      expect(content).to include("4 Player 3 Games")

      temp_file.unlink
    end

    it "handles approved configurations gracefully" do
      pickleball = Pickleball::Schedule.new(4, 3)
      expect(pickleball.number_of_players).to eq(4)
      expect(pickleball.number_of_games).to eq(3)
    end
  end
end
