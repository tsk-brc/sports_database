require 'rails_helper'

RSpec.describe Team, type: :model do
  describe 'validations' do
    subject { build(:team) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:league) }
    it { is_expected.to validate_presence_of(:city) }
    it { is_expected.to validate_presence_of(:conference) }
    it { is_expected.to validate_presence_of(:division) }
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to validate_uniqueness_of(:name).scoped_to(:sport_id) }
    it { is_expected.to validate_numericality_of(:founded_year).is_greater_than(1800).allow_nil }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to have_many(:player_teams).dependent(:destroy) }
    it { is_expected.to have_many(:players).through(:player_teams) }
    it { is_expected.to have_many(:daily_records).dependent(:destroy) }
    it { is_expected.to have_many(:yearly_records).dependent(:destroy) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:team)).to be_valid
    end
  end

  describe 'scopes' do
    let!(:mlb_sport) { create(:sport, :mlb) }
    let!(:nba_sport) { create(:sport, :nba) }
    let!(:mlb_team) { create(:team, sport: mlb_sport, conference: 'American League') }
    let!(:nba_team) { create(:team, sport: nba_sport, conference: 'Western Conference') }

    describe '.by_sport' do
      it 'returns teams for the specified sport' do
        expect(Team.by_sport(mlb_sport.id)).to include(mlb_team)
        expect(Team.by_sport(mlb_sport.id)).not_to include(nba_team)
      end
    end

    describe '.by_conference' do
      it 'returns teams for the specified conference' do
        expect(Team.by_conference('American League')).to include(mlb_team)
        expect(Team.by_conference('American League')).not_to include(nba_team)
      end
    end

    describe '.by_division' do
      it 'returns teams for the specified division' do
        expect(Team.by_division('East')).to include(mlb_team)
        expect(Team.by_division('East')).not_to include(nba_team)
      end
    end
  end

  describe 'instance methods' do
    let(:team) { create(:team) }

    describe '#full_name' do
      it 'returns the team name' do
        expect(team.full_name).to eq(team.name)
      end
    end

    describe '#current_players' do
      let!(:player) { create(:player) }
      let!(:current_association) { create(:player_team, player: player, team: team, end_date: nil) }
      let!(:past_association) { create(:player_team, player: create(:player), team: team, end_date: 1.month.ago) }

      it 'returns current players' do
        expect(team.current_players).to include(player)
      end
    end

    describe '#player_count' do
      let!(:player1) { create(:player) }
      let!(:player2) { create(:player) }
      let!(:current_association1) { create(:player_team, player: player1, team: team, end_date: nil) }
      let!(:current_association2) { create(:player_team, player: player2, team: team, end_date: nil) }
      let!(:past_association) { create(:player_team, player: create(:player), team: team, end_date: 1.month.ago) }

      it 'returns the count of current players' do
        expect(team.player_count).to eq(2)
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      let(:team) { build(:team, name: '  New York Yankees  ') }

      it 'strips whitespace from name' do
        team.save
        expect(team.name).to eq('New York Yankees')
      end
    end
  end
end 