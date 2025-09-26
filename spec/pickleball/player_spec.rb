require "spec_helper"

RSpec.describe Pickleball::Player do
  let(:player) { described_class.new(1) }

  describe "#initialize" do
    it "sets the player id" do
      expect(player.id).to eq(1)
    end

    it "initializes counts to zero" do
      expect(player.serve_count).to eq(0)
      expect(player.receive_count).to eq(0)
    end

    it "initializes empty partner and opponent hashes" do
      expect(player.partners).to eq({})
      expect(player.opponents).to eq({})
    end
  end

  describe "#increment_serve_count" do
    it "increments serve count" do
      expect { player.increment_serve_count }.to change { player.serve_count }.by(1)
    end
  end

  describe "#increment_receive_count" do
    it "increments receive count" do
      expect { player.increment_receive_count }.to change { player.receive_count }.by(1)
    end
  end

  describe "#add_partner" do
    it "adds a partner" do
      player.add_partner(2)
      expect(player.partner_count_with(2)).to eq(1)
    end

    it "does not add self as partner" do
      player.add_partner(1)
      expect(player.partner_count_with(1)).to eq(0)
    end

    it "increments existing partner count" do
      player.add_partner(2)
      player.add_partner(2)
      expect(player.partner_count_with(2)).to eq(2)
    end
  end

  describe "#add_opponent" do
    it "adds an opponent" do
      player.add_opponent(2)
      expect(player.opponent_count_with(2)).to eq(1)
    end

    it "does not add self as opponent" do
      player.add_opponent(1)
      expect(player.opponent_count_with(1)).to eq(0)
    end

    it "increments existing opponent count" do
      player.add_opponent(2)
      player.add_opponent(2)
      expect(player.opponent_count_with(2)).to eq(2)
    end
  end
end
