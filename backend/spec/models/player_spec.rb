require 'rails_helper'

RSpec.describe Player, type: :model do
  describe 'validations' do
    subject { build(:player) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:birth_date) }
    it { is_expected.to validate_presence_of(:position) }
    it { is_expected.to validate_numericality_of(:height).is_greater_than(0).allow_nil }
    it { is_expected.to validate_numericality_of(:weight).is_greater_than(0).allow_nil }
  end

  describe 'uniqueness validations' do
    let(:mlb_sport) { create(:sport, :mlb) }
    let(:nba_sport) { create(:sport, :nba) }

    before { create(:player, name: 'John Doe', sport: mlb_sport) }

    it 'validates uniqueness of name scoped to sport_id' do
      # Same name, same sport should fail
      duplicate_player = build(:player, name: 'John Doe', sport: mlb_sport)
      expect(duplicate_player).not_to be_valid
      expect(duplicate_player.errors[:name]).to include('has already been taken')

      # Same name, different sport should pass
      different_sport_player = build(:player, name: 'John Doe', sport: nba_sport)
      expect(different_sport_player).to be_valid
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to have_many(:player_teams).dependent(:destroy) }
    it { is_expected.to have_many(:teams).through(:player_teams) }
    it { is_expected.to have_many(:daily_records).dependent(:destroy) }
    it { is_expected.to have_many(:yearly_records).dependent(:destroy) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:player)).to be_valid
    end
  end

  describe 'scopes' do
    let(:sport) { create(:sport, :mlb) }
    let(:pitcher) { create(:player, position: 'Pitcher', sport: sport) }
    let(:catcher) { create(:player, position: 'Catcher', sport: sport) }

    describe '.by_position' do
      it 'returns players for the specified position' do
        expect(described_class.by_position('Pitcher')).to include(pitcher)
        expect(described_class.by_position('Catcher')).to include(catcher)
      end
    end
  end

  describe 'instance methods' do
    let(:sport) { create(:sport, :mlb) }
    let(:player) { create(:player, birth_date: 25.years.ago, sport: sport) }

    describe '#age' do
      it 'calculates age correctly' do
        expect(player.age).to eq(25)
      end
    end

    describe '#current_team' do
      let(:current_team) { create(:team, sport: sport) }

      it 'returns the current team' do
        create(:player_team, player: player, team: current_team, end_date: nil)
        expect(player.current_team).to eq(current_team)
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      it 'strips whitespace from name' do
        player = build(:player, name: '  John Doe  ', sport: create(:sport, :mlb))
        player.save!
        expect(player.name).to eq('John Doe')
      end
    end
  end
end
