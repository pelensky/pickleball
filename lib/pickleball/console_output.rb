module Pickleball
  class ConsoleOutput
    def self.cache_loaded(score)
      puts "Using cached solution (score: #{score})"
    end

    def self.perfect_solution_found(iterations, score)
      puts "Found perfect solution after #{iterations} iterations (score: #{score}) - caching for future use"
    end

    def self.best_solution_found(score)
      puts "Best solution found with score: #{score}" if score > 0
    end

    def self.progress_update(message)
      puts "🔄 #{message}"
    end

    def self.new_best_score_found(score, iteration)
      puts "📈 New best score: #{score} (iteration #{iteration})"
    end

    def self.cache_warning(message)
      puts "Warning: Could not load cache file: #{message}"
    end

    def self.csv_cache_used
      puts "Using cached CSV content"
    end

    def self.fairness_validation_failed(players, games, report)
      puts "WARNING: Pickleball schedule fairness validation failed!"
      puts "Configuration: #{players} players, #{games} games"
      puts report
      puts "\nThis schedule may have unfair partnerships or serve/receive distribution."
      puts "Consider using a different number of games or players for better fairness."
    end

    def self.tournament_fairness_report(tournament)
      players = tournament.players

      puts "\n=== #{tournament.number_of_players}-Player Tournament Fairness Report ==="
      puts "Games:"
      tournament.games.each { |g| puts "  Game #{g.game_number}: #{g.serving_team} vs #{g.receiving_team}" }

      puts "\nPlaying Time Analysis:"
      players.each do |player|
        games_played = tournament.games.count { |g| g.all_players.include?(player.id) }
        puts "  Player #{player.id}: #{games_played} games"
      end

      puts "\nPartnership Analysis:"
      players.each do |player|
        puts "  Player #{player.id}: #{player.partners}"
      end

      puts "\nServe/Receive Analysis:"
      players.each do |player|
        puts "  Player #{player.id}: serve=#{player.serve_count}, receive=#{player.receive_count}"
      end

      puts "\nBalance Summary:"
      games_played = players.map { |p| tournament.games.count { |g| g.all_players.include?(p.id) } }
      serve_counts = players.map(&:serve_count)
      receive_counts = players.map(&:receive_count)

      puts "  Games played: min=#{games_played.min}, max=#{games_played.max}, diff=#{games_played.max - games_played.min}"
      puts "  Serve counts: min=#{serve_counts.min}, max=#{serve_counts.max}, diff=#{serve_counts.max - serve_counts.min}"
      puts "  Receive counts: min=#{receive_counts.min}, max=#{receive_counts.max}, diff=#{receive_counts.max - receive_counts.min}"
    end

    def self.optimization_header(players, games, iterations)
      puts "=== Pickleball Schedule Optimization ==="
      puts "Players: #{players}, Games: #{games}, Iterations: #{iterations}"
      puts
    end

    def self.perfect_score_impossible(reason, theoretical_max)
      puts "ℹ️  Perfect score (100) is mathematically impossible for this configuration."
      puts "   Reason: #{reason}"
      puts "   Theoretical maximum: ~#{theoretical_max}"
      puts "   Will search for the best achievable score instead."
      puts
    end

    def self.perfect_solution_found_at_iteration(iteration, score)
      puts "🎯 PERFECT SOLUTION found at iteration #{iteration} (score: #{score}) - CSV cached"
    end

    def self.theoretical_maximum_reached(iteration, score)
      puts "🎯 THEORETICAL MAXIMUM reached at iteration #{iteration} (score: #{score}) - CSV cached"
    end

    def self.new_best_solution_found(iteration, score)
      puts "📈 New best solution at iteration #{iteration} (score: #{score}) - CSV cached"
    end

    def self.excellent_score_found_early_stopping(score)
      puts "ℹ️  Found excellent score (#{score}) and perfect is impossible - stopping early"
    end

    def self.theoretical_max_reached_immediate_stop(score, theoretical_max)
      puts "ℹ️  Found score (#{score}) equal to theoretical max (#{theoretical_max}) - stopping immediately"
    end

    def self.theoretical_max_reached_early_stop(score, theoretical_max, iterations)
      puts "ℹ️  Found score (#{score}) close to theoretical max (#{theoretical_max}) - stopping early after #{iterations} iterations"
    end

    def self.optimization_results_header
      puts
      puts "=== OPTIMIZATION RESULTS ==="
    end

    def self.perfect_solutions_found(count, first_iteration, last_iteration)
      puts "🎯 Found #{count} PERFECT solutions (score: 100)"
      puts "   First perfect solution found at iteration: #{first_iteration}"
      puts "   Last perfect solution found at iteration: #{last_iteration}"
    end

    def self.best_solution_summary(score, iteration)
      puts "📈 Best solution found:"
      puts "   Score: #{score}"
      puts "   Found at iteration: #{iteration}"
    end

    def self.no_solutions_found
      puts "❌ No solutions found"
    end

    def self.cache_statistics_header
      puts
      puts "=== CACHE STATISTICS ==="
    end

    def self.cache_statistics(stats)
      puts "Total cached solutions: #{stats[:total_cached]}"
      puts "Perfect solutions cached: #{stats[:perfect_solutions]}"
      puts "Cache keys: #{stats[:cache_keys].join(", ")}"
    end

    def self.recommendations_header
      puts
      puts "=== RECOMMENDATIONS ==="
    end

    def self.perfect_solutions_recommendation
      puts "✅ This configuration has perfect solutions! Use it for tournaments."
      puts "   Perfect solutions are now cached for instant retrieval."
    end

    def self.excellent_solutions_recommendation(score)
      puts "✅ This configuration has excellent solutions (score: #{score})."
      puts "   Consider using this for tournaments."
    end

    def self.good_solutions_recommendation(score)
      puts "✅ This configuration has good solutions (score: #{score})."
      puts "   Consider using this for tournaments."
    end

    def self.fair_solutions_recommendation(score)
      puts "⚠️  This configuration has fair solutions (score: #{score})."
      puts "   You might want to try different numbers of players or games."
    end

    def self.poor_solutions_recommendation(score)
      puts "❌ This configuration has poor solutions (score: #{score})."
      puts "   Try different numbers of players or games."
    end

    def self.challenging_configuration_recommendation
      puts "❌ This configuration is challenging. Try different parameters."
    end

    def self.multi_configuration_header
      puts "=== Multi-Configuration Optimization ==="
      puts "Testing multiple player/game combinations..."
      puts
    end

    def self.testing_configuration(players, games)
      puts "Testing #{players} players, #{games} games..."
      puts
    end

    def self.configuration_separator
      puts
      puts "=" * 50
      puts
    end

    def self.final_cache_statistics_header
      puts "=== FINAL CACHE STATISTICS ==="
    end

    def self.invalid_parameters_error
      puts "Error: Players must be at least 2, games must be at least 1"
    end

    def self.cache_cleared
      puts "Cache cleared successfully!"
    end

    def self.usage_instructions
      puts "Usage:"
      puts "  ruby bin/optimize <players> <games> [iterations] [--pedantic]"
      puts "  ruby bin/optimize all"
      puts "  ruby bin/optimize clear_cache"
      puts "  ruby bin/optimize stats"
      puts
      puts "Examples:"
      puts "  ruby bin/optimize 4 3 5000    # Run 5000 iterations for 4 players, 3 games"
      puts "  ruby bin/optimize 5 5 5000    # Run 5000 iterations for 5 players, 5 games"
      puts "  ruby bin/optimize 6 6 5000    # Run 5000 iterations for 6 players, 6 games"
      puts "  ruby bin/optimize 7 7 5000    # Run 5000 iterations for 7 players, 7 games"
      puts "  ruby bin/optimize 6 6 5000 --pedantic  # Run 5000 iterations (vs default 1000)"
      puts "  ruby bin/optimize all         # Test all configurations (4x3, 5x5, 6x6, 7x7) with 1000 iterations each"
      puts "  ruby bin/optimize all --pedantic  # Test all configurations with 5000 iterations each"
      puts "  ruby bin/optimize clear_cache # Clear all cached solutions"
      puts "  ruby bin/optimize stats       # Show cache statistics"
      puts
      puts "Options:"
      puts "  --pedantic       Run 5000 iterations instead of 1000 (for more thorough search)"
    end

    def self.break_pattern_analysis_header
      puts "=== BREAK PATTERN ANALYSIS ==="
    end

    def self.no_breaks_found
      puts "No breaks found (all players play in every game)"
    end

    def self.break_sequences_header
      puts "Break sequences:"
    end

    def self.break_sequence(game, players, count)
      puts "  Game #{game}: Players #{players.join(", ")} resting (#{count} players)"
    end

    def self.sequential_breaks_count(count)
      puts "  Sequential breaks: #{count} (ideal for 5 players)"
    end

    def self.solution_saved_to(filepath)
      puts "💾 Best solution saved to: #{filepath}"
    end
  end
end
