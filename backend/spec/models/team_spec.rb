require 'rails_helper'

RSpec.describe Team, type: :model do
  let(:sport) { create(:sport, :mlb) }

  describe 'validations' do
    subject { build(:team, sport: sport) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:conference) }
    it { is_expected.to validate_presence_of(:division) }
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to validate_numericality_of(:founded_year).is_greater_than(1800).allow_nil }
  end

  describe 'uniqueness validations' do
    let(:sport2) { create(:sport, :nba) }

    before { create(:team, name: 'Yankees', sport: sport) }

    it 'validates uniqueness of name scoped to sport_id' do
      # Same name, same sport should fail
      duplicate_team = build(:team, name: 'Yankees', sport: sport)
      expect(duplicate_team).not_to be_valid
      expect(duplicate_team.errors[:name]).to include('has already been taken')

      # Same name, different sport should pass
      different_sport_team = build(:team, name: 'Yankees', sport: sport2)
      expect(different_sport_team).to be_valid
    end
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
      expect(build(:team, sport: sport)).to be_valid
    end
  end

  describe 'scopes' do
    let(:sport2) { create(:sport, :nba) }
    let(:mlb_team) { create(:team, :mlb, conference: 'American League', sport: sport) }
    let(:nba_team) { create(:team, :nba, conference: 'Western Conference', sport: sport2) }

    before do
      mlb_team
      nba_team
    end

    describe '.by_sport' do
      it 'returns teams for the specified sport' do
        expect(described_class.by_sport(mlb_team.sport.id)).to include(mlb_team)
        expect(described_class.by_sport(mlb_team.sport.id)).not_to include(nba_team)
      end
    end

    describe '.by_conference' do
      it 'returns teams for the specified conference' do
        expect(described_class.by_conference('American League')).to include(mlb_team)
        expect(described_class.by_conference('American League')).not_to include(nba_team)
      end
    end

    describe '.by_division' do
      it 'returns teams for the specified division' do
        expect(described_class.by_division('East')).to include(mlb_team)
        expect(described_class.by_division('East')).not_to include(nba_team)
      end
    end
  end

  describe 'instance methods' do
    let(:team) { create(:team, sport: sport) }

    describe '#full_name' do
      it 'returns the team name' do
        expect(team.full_name).to eq(team.name)
      end
    end

    describe '#current_players' do
      let(:current_player) { create(:player, sport: sport) }

      it 'returns current players' do
        create(:player_team, player: current_player, team: team, end_date: nil)
        expect(team.current_players).to include(current_player)
      end
    end

    describe '#player_count' do
      let(:first_player) { create(:player, sport: sport) }
      let(:second_player) { create(:player, sport: sport) }

      it 'returns the count of current players' do
        create(:player_team, player: first_player, team: team, end_date: nil)
        create(:player_team, player: second_player, team: team, end_date: nil)
        expect(team.player_count).to eq(2)
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      it 'strips whitespace from name' do
        team = build(:team, name: '  New York Yankees  ', sport: sport)
        team.save!
        expect(team.name).to eq('New York Yankees')
      end
    end
  end
end
