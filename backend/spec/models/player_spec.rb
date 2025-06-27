require 'rails_helper'

RSpec.describe Player, type: :model do
  describe 'validations' do
    subject { build(:player) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:position) }
    it { is_expected.to validate_presence_of(:birth_date) }
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:sport_id) }
    it { is_expected.to validate_numericality_of(:height).is_greater_than(0).allow_nil }
    it { is_expected.to validate_numericality_of(:weight).is_greater_than(0).allow_nil }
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
    let!(:mlb_sport) { create(:sport, :mlb) }
    let!(:nba_sport) { create(:sport, :nba) }
    let!(:mlb_player) { create(:player, sport: mlb_sport) }
    let!(:nba_player) { create(:player, sport: nba_sport) }

    describe '.by_sport' do
      it 'returns players for the specified sport' do
        expect(described_class.by_sport(mlb_sport)).to contain_exactly(mlb_player)
      end
    end

    describe '.by_position' do
      let!(:pitcher) { create(:player, position: 'Pitcher') }
      let!(:catcher) { create(:player, position: 'Catcher') }

      it 'returns players for the specified position' do
        expect(described_class.by_position('Pitcher')).to contain_exactly(pitcher)
      end
    end
  end

  describe 'instance methods' do
    let(:player) { create(:player, birth_date: 25.years.ago) }

    describe '#age' do
      it 'calculates age correctly' do
        expect(player.age).to eq(25)
      end
    end

    describe '#current_team' do
      let!(:current_team) { create(:team) }
      let!(:current_association) { create(:player_team, player: player, team: current_team, end_date: nil) }
      let!(:past_association) { create(:player_team, player: player, team: create(:team), end_date: 1.month.ago) }

      it 'returns the current team' do
        expect(player.current_team).to eq(current_team)
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      let(:player) { build(:player, name: '  John Doe  ') }

      it 'strips whitespace from name' do
        player.save!
        expect(player.name).to eq('John Doe')
      end
    end
  end
end 