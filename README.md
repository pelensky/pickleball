# Pickleball Round Robin Generator

A Ruby application that generates mathematically optimal round-robin tournaments for pickleball using a sophisticated constraint-based algorithm focused on fairness.

## The Algorithm: Opposition-First Constraint Solving

Our algorithm prioritizes **opposition fairness** above all else, then balances partnerships and serve/receive distribution. This reflects real pickleball tournament priorities where players want to compete against everyone equally.

### Core Algorithm Decisions

**1. Opposition-First Approach**
- **Priority**: Every player must play against every other player at least once
- **Penalty**: -20 points for each missing opposition
- **Rationale**: Players join tournaments to compete against different opponents

**2. Partnership Balance**
- **Priority**: Players should partner with others as equally as possible
- **Weight**: 40% of total fairness score
- **Penalty**: -10 points for each missing partnership when mathematically possible

**3. Serve/Receive Distribution**
- **Priority**: Players should serve and receive first roughly equally
- **Weight**: 20% each for serve and receive balance
- **Tolerance**: Allows 1-2 game difference for mathematical feasibility

**4. Break Distribution**
- **Priority**: Minimize consecutive breaks (less important than partnerships)
- **Weight**: Lower priority, only penalizes excessive consecutive breaks
- **Rationale**: Some breaks are mathematically necessary for larger groups

### Fairness Scoring System (0-100 points)

```
Partnership Fairness:    40% (most important)
Opposition Balance:      20% (critical for tournament experience)  
Serve Distribution:      20% (important for game fairness)
Receive Distribution:    20% (important for game fairness)
Break Distribution:      <1% (nice to have, not critical)
```

**Score Interpretation:**
- **100**: Perfect fairness (all players play against everyone, partner equally)
- **95-99**: Excellent fairness (minor mathematical variations)
- **85-94**: Good fairness (some unavoidable imbalances)
- **Below 85**: Fair but with noticeable imbalances

## Quick Start

```bash
# Install dependencies
bundle install

# Generate a tournament for 4 players, 3 games
ruby bin/optimize 4 3

# Test all common configurations
ruby bin/optimize all

# Run with maximum thoroughness
ruby bin/optimize all --pedantic
```

## Key Features

### `optimize all` - Multi-Configuration Testing

Tests all common tournament configurations to find the best player/game combinations:

```bash
# Quick test (1000 iterations each)
ruby bin/optimize all

# Thorough test (5000 iterations each)  
ruby bin/optimize all --pedantic
```

**What it tests:**
- **4 players, 3 games** - Quick tournament for small groups
- **5 players, 5 games** - Balanced tournament with perfect fairness potential
- **6 players, 6 games** - Medium-sized tournament
- **7 players, 6 games** - Larger tournament (6 games is optimal for 7 players)

**Sample Output:**
```
=== Multi-Configuration Optimization ===
Testing 4 players, 3 games...
  🎯 PERFECT SOLUTION found at iteration 1 (score: 100)
Testing 5 players, 5 games...
  🎯 PERFECT SOLUTION found at iteration 1 (score: 100)
Testing 6 players, 6 games...
  🎯 PERFECT SOLUTION found at iteration 3 (score: 100)
Testing 7 players, 6 games...
  📈 Best score: 85 (FAIR - challenging configuration)

=== CONFIGURATION RANKINGS ===
1. 4 players, 3 games: 🎯 PERFECT (100)
2. 5 players, 5 games: 🎯 PERFECT (100)  
3. 6 players, 6 games: 🎯 PERFECT (100)
4. 7 players, 6 games: ⚠️ FAIR (85)
```

### `--pedantic` Flag - Maximum Thoroughness

The `--pedantic` flag runs 5000 iterations instead of 1000, providing the most thorough search possible:

```bash
# Maximum thoroughness for a specific configuration
ruby bin/optimize 6 6 --pedantic

# Maximum thoroughness for all configurations
ruby bin/optimize all --pedantic
```

**When to use `--pedantic`:**
- You want the absolute best possible tournament schedule
- You're planning an important tournament
- You have time for a more thorough search (takes 5x longer)

## Intelligent Caching System

Our caching system automatically stores perfect solutions for instant retrieval:

### How Caching Works

**Automatic Caching:**
- Perfect solutions (score: 100) are cached immediately
- Good solutions (score: 95+) are cached for future use
- Cache persists between sessions in `cache/solutions.json`

**Instant Retrieval:**
```bash
# First run: Finds and caches perfect solution
ruby bin/optimize 4 3
# Output: "🎯 PERFECT SOLUTION found at iteration 1 (score: 100) - caching for future use"

# Second run: Uses cached solution instantly  
ruby bin/optimize 4 3
# Output: "Using cached solution (score: 100)"
```

**Cache Management:**
```bash
# Check cache statistics
ruby bin/optimize stats

# Clear cache (useful for testing)
ruby bin/optimize clear_cache
```

**Cache Benefits:**
- **Performance**: Perfect solutions load instantly
- **Consistency**: Same configuration always produces identical results
- **Reliability**: Optimal solutions are preserved and reused

## Mathematical Feasibility

Our algorithm includes mathematical analysis to determine if perfect fairness is achievable:

### Perfect Score Analysis

The system automatically analyzes whether a perfect score (100) is mathematically possible:

```bash
=== MATHEMATICAL ANALYSIS ===
Perfect Score (100): POSSIBLE/IMPOSSIBLE
Theoretical Max Score: 95-100
```

**Factors considered:**
- Total opposition opportunities vs. required oppositions
- Total partnership opportunities vs. required partnerships  
- Serve/receive balance constraints
- Minimum games needed for basic fairness

### Configuration Recommendations

Based on mathematical analysis and extensive testing:

| Configuration | Perfect Score | Status | Recommendation |
|---------------|---------------|--------|----------------|
| **4 players, 3 games** | ✅ 100 | Perfect | Ideal for small groups |
| **5 players, 5 games** | ✅ 100 | Perfect | Excellent balance |
| **6 players, 6 games** | ✅ 100 | Perfect | Great for medium groups |
| **7 players, 6 games** | ⚠️ 85 | Fair | Challenging configuration |

## Output Format

Generated CSV files include comprehensive tournament information:

1. **Score Sheet** - Template for tracking game scores
2. **Game Rotation** - Serving/receiving teams for each game
3. **Player Positions** - Each player's role per game (serving/receiving/break)
4. **Serve/Receive Count** - Fairness analysis of serving distribution
5. **Partnership Breakdown** - How often each player partners with others
6. **Opposition Breakdown** - How often each player plays against others
7. **Mathematical Analysis** - Feasibility analysis and theoretical maximums

## Algorithm Performance

**Speed:** Typically finds solutions in 1-50 iterations
**Quality:** Consistently achieves 95-100 fairness scores for optimal configurations
**Scalability:** Works for any number of players (2+)
**Reliability:** Perfect solutions are automatically cached and reused

## Installation & Usage

```bash
# Clone and install
git clone <repository-url>
cd pickleball
bundle install

# Generate tournaments
ruby bin/optimize 4 3          # 4 players, 3 games
ruby bin/optimize 5 5 1000     # 5 players, 5 games, 1000 iterations
ruby bin/optimize all           # Test all configurations
ruby bin/optimize all --pedantic # Thorough test of all configurations

# Check results
ls results/                     # View generated tournament files
ruby bin/optimize stats         # Check cache statistics
```

## Programmatic Usage

```ruby
require_relative "lib/pickleball"

# Generate tournament
tournament = Pickleball::Schedule.new(4, 3)

# Access player statistics
tournament.player_stats.each do |player|
  puts "Player #{player.id}: #{player.serve_count} serves, #{player.receive_count} receives"
end

# Generate CSV
csv_generator = Object.new
csv_generator.extend(Pickleball::CSVGeneration)
csv_generator.extend(Pickleball::FairnessCalculations)
csv_content = csv_generator.generate_csv_from_solution(4, 3, tournament.games.map { |g| [g.serving_players, g.receiving_players] })
```

## Testing

```bash
bundle exec rspec
```

Comprehensive test suite covering:
- Algorithm correctness and fairness calculations
- CSV generation and formatting
- Caching system functionality
- Integration scenarios and edge cases

## Requirements

- Ruby 3.1.0 or higher
- No external dependencies beyond standard library and RSpec

---

**The algorithm prioritizes what matters most in pickleball tournaments: fair competition against all opponents, balanced partnerships, and equitable serve/receive distribution.**