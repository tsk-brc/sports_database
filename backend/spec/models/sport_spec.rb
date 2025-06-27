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
      it 'returns only basketball sports' do
        expect(described_class.basketball).to contain_exactly(nba)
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
      it 'returns true for basketball sports' do
        nba_sport = create(:sport, :nba)
        expect(nba_sport.basketball?).to be true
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
end
