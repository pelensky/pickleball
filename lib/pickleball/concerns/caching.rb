require "json"
require "fileutils"

module Pickleball
  module Caching
    CACHE_FILE = "cache/solutions.json"

    def cache_key(players, games)
      "#{players}_#{games}"
    end

    def get(players, games)
      cache[cache_key(players, games)]
    end

    def set(players, games, solution, score)
      key = cache_key(players, games)
      existing = cache[key]

      if existing.nil? || score > (existing[:score] || 0)
        cache[key] = {solution: solution, score: score}
        save_cache
        return true
      end

      false
    end

    def has_perfect_solution?(players, games)
      key = cache_key(players, games)
      cached = cache[key]
      return false unless cached
      (cached[:score] || 0) >= 100
    end

    def clear
      @cache = {}
      File.delete(CACHE_FILE) if File.exist?(CACHE_FILE)
    end

    def stats
      {
        total_cached: cache.size,
        perfect_solutions: cache.values.count { |v| (v[:score] || 0) >= 100 },
        cache_keys: cache.keys
      }
    end

    def generate_csv_from_solution(players, games, solution, include_early_start_bonus: false)
      csv_generator = Object.new
      csv_generator.extend(Pickleball::CSVGeneration)
      csv_generator.extend(Pickleball::FairnessCalculations)
      csv_generator.generate_csv_from_solution(players, games, solution, include_early_start_bonus: include_early_start_bonus)
    end

    private

    def cache
      @cache ||= load_cache
    end

    def load_cache
      return {} unless File.exist?(CACHE_FILE)
      JSON.parse(File.read(CACHE_FILE))
    rescue
      {}
    end

    def save_cache
      FileUtils.mkdir_p(File.dirname(CACHE_FILE))
      File.write(CACHE_FILE, JSON.generate(cache))
    end
  end
end
