require 'rails_helper'

RSpec.describe Sport, type: :model do
  describe 'validations' do
    subject { build(:sport) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:code) }

    # MySQLは大文字小文字を区別しないため、uniquenessのcase_sensitiveテストはスキップ
    unless ActiveRecord::Base.connection.adapter_name.downcase.include?('mysql')
      it { is_expected.to validate_uniqueness_of(:name) }
      it { is_expected.to validate_uniqueness_of(:code) }
    end
    it { is_expected.to allow_value('MLB').for(:code) }
    it { is_expected.not_to allow_value('mlb').for(:code) }
    it { is_expected.not_to allow_value('MLB1').for(:code) }
    it { is_expected.not_to allow_value('M').for(:code) }
  end

  describe 'associations' do
    it { is_expected.to have_many(:players).dependent(:destroy) }
    it { is_expected.to have_many(:teams).dependent(:destroy) }
    it { is_expected.to have_many(:daily_records).dependent(:destroy) }
    it { is_expected.to have_many(:yearly_records).dependent(:destroy) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:sport)).to be_valid
    end
  end

  describe 'scopes' do
    let!(:mlb) { create(:sport, :mlb) }
    let!(:npb) { create(:sport, :npb) }
    let!(:nba) { create(:sport, :nba) }
    let!(:nfl) { create(:sport, :nfl) }

    describe '.baseball' do
      it 'returns only baseball sports' do
        expect(described_class.baseball).to contain_exactly(mlb, npb)
      end
    end

    describe '.basketball' do
      let!(:bleague) { create(:sport, code: 'B.LEAGUE', name: 'B.LEAGUE') }

      it 'returns only basketball sports (NBA and B.LEAGUE)' do
        expect(described_class.basketball).to contain_exactly(nba, bleague)
      end
    end

    describe '.football' do
      it 'returns only football sports' do
        expect(described_class.football).to contain_exactly(nfl)
      end
    end
  end

  describe 'instance methods' do
    let(:sport) { create(:sport, :mlb) }

    describe '#baseball?' do
      it 'returns true for baseball sports' do
        expect(sport.baseball?).to be true
      end

      it 'returns false for non-baseball sports' do
        nba_sport = create(:sport, :nba)
        expect(nba_sport.baseball?).to be false
      end
    end

    describe '#basketball?' do
      it 'returns true for basketball sports (NBA and B.LEAGUE)' do
        nba_sport = create(:sport, :nba)
        bleague_sport = create(:sport, code: 'B.LEAGUE', name: 'B.LEAGUE')
        expect(nba_sport.basketball?).to be true
        expect(bleague_sport.basketball?).to be true
      end

      it 'returns false for non-basketball sports' do
        expect(sport.basketball?).to be false
      end
    end

    describe '#football?' do
      it 'returns true for football sports' do
        nfl_sport = create(:sport, :nfl)
        expect(nfl_sport.football?).to be true
      end

      it 'returns false for non-football sports' do
        expect(sport.football?).to be false
      end
    end
  end

  describe 'stat_fields and calculate_stats for basketball' do
    let(:nba) { create(:sport, code: 'NBA', name: 'NBA') }
    let(:bleague) { create(:sport, code: 'B.LEAGUE', name: 'B.LEAGUE') }
    let(:basketball_stats) do
      {
        'points' => 30,
        'field_goals' => 10,
        'field_goal_attempts' => 20,
        'three_pointers' => 3,
        'three_point_attempts' => 7,
        'free_throws' => 7,
        'free_throw_attempts' => 8,
      }
    end

    it 'returns correct stat_fields for NBA and B.LEAGUE' do
      expect(nba.stat_fields.keys).to include(:offense, :defense)
      expect(bleague.stat_fields.keys).to include(:offense, :defense)
    end

    it 'calculates field_goal_percentage for NBA and B.LEAGUE' do
      expect(nba.calculate_stats(basketball_stats, 'field_goal_percentage')).to eq(0.5)
      expect(bleague.calculate_stats(basketball_stats, 'field_goal_percentage')).to eq(0.5)
    end

    it 'calculates three_point_percentage for NBA and B.LEAGUE' do
      expect(nba.calculate_stats(basketball_stats, 'three_point_percentage')).to eq(0.429)
      expect(bleague.calculate_stats(basketball_stats, 'three_point_percentage')).to eq(0.429)
    end

    it 'calculates free_throw_percentage for NBA and B.LEAGUE' do
      expect(nba.calculate_stats(basketball_stats, 'free_throw_percentage')).to eq(0.875)
      expect(bleague.calculate_stats(basketball_stats, 'free_throw_percentage')).to eq(0.875)
    end
  end
end
