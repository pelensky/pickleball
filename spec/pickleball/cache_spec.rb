require "spec_helper"

RSpec.describe Pickleball::Cache do
  before do
    described_class.clear
  end

  describe ".cache_key" do
    it "generates consistent cache keys" do
      key1 = described_class.cache_key(4, 3)
      key2 = described_class.cache_key(4, 3)
      expect(key1).to eq(key2)
      expect(key1).to eq("4_3")
    end

    it "generates different keys for different parameters" do
      key1 = described_class.cache_key(4, 3)
      key2 = described_class.cache_key(5, 3)
      key3 = described_class.cache_key(4, 5)
      expect(key1).not_to eq(key2)
      expect(key1).not_to eq(key3)
      expect(key2).not_to eq(key3)
    end
  end

  describe ".set and .get" do
    it "stores and retrieves solutions" do
      solution = [[[1, 2], [3, 4]], [[1, 3], [2, 4]]]
      score = 100

      described_class.set(4, 3, solution, score)
      cached = described_class.get(4, 3)

      expect(cached[:solution]).to eq(solution)
      expect(cached[:score]).to eq(score)
    end
  end

  describe ".has_perfect_solution?" do
    it "returns false when no solution is cached" do
      expect(described_class.has_perfect_solution?(4, 3)).to be false
    end

    it "returns false when solution score is below 100" do
      solution = [[[1, 2], [3, 4]]]
      described_class.set(4, 3, solution, 95)
      expect(described_class.has_perfect_solution?(4, 3)).to be false
    end

    it "returns true when solution score is 100 or higher" do
      solution = [[[1, 2], [3, 4]]]
      described_class.set(4, 3, solution, 100)
      expect(described_class.has_perfect_solution?(4, 3)).to be true

      described_class.set(5, 4, solution, 105)
      expect(described_class.has_perfect_solution?(5, 4)).to be true
    end
  end

  describe ".clear" do
    it "removes all cached solutions" do
      described_class.set(4, 3, [[[1, 2], [3, 4]]], 100)
      described_class.set(5, 4, [[[1, 2], [3, 4]]], 95)

      expect(described_class.stats[:total_cached]).to eq(2)

      described_class.clear

      expect(described_class.stats[:total_cached]).to eq(0)
      expect(described_class.has_perfect_solution?(4, 3)).to be false
    end
  end

  describe ".stats" do
    it "returns cache statistics" do
      described_class.set(4, 3, [[[1, 2], [3, 4]]], 100)
      described_class.set(5, 5, [[[1, 2], [3, 4]]], 95)
      described_class.set(6, 6, [[[1, 2], [3, 4]]], 100)

      stats = described_class.stats

      expect(stats[:total_cached]).to eq(3)
      expect(stats[:perfect_solutions]).to eq(2)
      expect(stats[:cache_keys]).to contain_exactly("4_3", "5_5", "6_6")
    end
  end
end
