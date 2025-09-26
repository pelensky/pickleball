require_relative "player"

module Pickleball
  class PlayerStatsCalculator
    def self.calculate(games, number_of_players)
      players = create_players(number_of_players)

      games.each do |game|
        update_player_stats(players, game)
      end

      players
    end

    class << self
      private

      def create_players(number_of_players)
        (1..number_of_players).map { |id| Player.new(id) }
      end

      def update_player_stats(players, game)
        game.serving_players.each { |player_id| find_player(players, player_id).increment_serve_count }
        game.receiving_players.each { |player_id| find_player(players, player_id).increment_receive_count }
        update_partnerships(players, game)
        update_opponents(players, game)
      end

      def update_partnerships(players, game)
        game.serving_players.each do |player_id|
          game.serving_players.each do |partner_id|
            next if player_id == partner_id
            find_player(players, player_id).add_partner(partner_id)
          end
        end

        game.receiving_players.each do |player_id|
          game.receiving_players.each do |partner_id|
            next if player_id == partner_id
            find_player(players, player_id).add_partner(partner_id)
          end
        end
      end

      def update_opponents(players, game)
        game.serving_players.each do |serving_player|
          game.receiving_players.each do |receiving_player|
            find_player(players, serving_player).add_opponent(receiving_player)
            find_player(players, receiving_player).add_opponent(serving_player)
          end
        end
      end

      def find_player(players, player_id)
        players.find { |p| p.id == player_id }
      end
    end
  end
end
