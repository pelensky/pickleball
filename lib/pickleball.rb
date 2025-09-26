require_relative "pickleball/concerns/fairness_calculations"
require_relative "pickleball/concerns/csv_generation"
require_relative "pickleball/concerns/caching"
require_relative "pickleball/player"
require_relative "pickleball/game"
require_relative "pickleball/tournament_optimizer"
require_relative "pickleball/game_factory"
require_relative "pickleball/player_stats_calculator"
require_relative "pickleball/schedule"
require_relative "pickleball/console_output"

module Pickleball
  class Error < StandardError; end

  class Cache
    extend Caching
  end
end
