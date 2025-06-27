require 'rails_helper'

RSpec.describe YearlyRecord, type: :model do
  let(:sport) { create(:sport, :mlb) }
  let(:player) { create(:player, sport: sport) }
  let(:team) { create(:team, sport: sport) }

  before do
    create(:player_team, player: player, team: team, start_date: Date.new(2010, 1, 1), end_date: Date.new(2030, 12, 31))
  end

  describe 'validations' do
    subject { build(:yearly_record, sport: sport, player: player, team: team) }

    it { is_expected.to belong_to(:player) }
    it { is_expected.to belong_to(:team) }
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to validate_presence_of(:year) }
    it { is_expected.to validate_presence_of(:stats) }
    it { is_expected.to validate_uniqueness_of(:player_id).scoped_to(:team_id, :sport_id, :year) }
    it { is_expected.to validate_numericality_of(:year).only_integer.is_greater_than(1800) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:player) }
    it { is_expected.to belong_to(:team) }
    it { is_expected.to belong_to(:sport) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:yearly_record, sport: sport, player: player, team: team)).to be_valid
    end
  end

  describe 'scopes' do
    before do
      @current_year = create(:yearly_record, year: Time.current.year, sport: sport, player: player, team: team)
      @last_year = create(:yearly_record, year: Time.current.year - 1, sport: sport, player: player, team: team)
      @old = create(:yearly_record, year: Time.current.year - 10, sport: sport, player: player, team: team)
    end

    describe '.current_year' do
      it 'returns records for the current year' do
        expect(described_class.current_year).to include(@current_year)
        expect(described_class.current_year).not_to include(@last_year, @old)
      end
    end

    describe '.by_year' do
      it 'returns records for the specified year' do
        expect(described_class.by_year(Time.current.year)).to include(@current_year)
        expect(described_class.by_year(Time.current.year - 1)).to include(@last_year)
      end
    end

    describe '.recent_years' do
      it 'returns records from the last 5 years' do
        expect(described_class.recent_years).to include(@current_year, @last_year)
        expect(described_class.recent_years).not_to include(@old)
      end
    end
  end

  describe 'instance methods' do
    let(:yearly_record) { create(:yearly_record, sport: sport, player: player, team: team) }

    describe '#stat_value' do
      context 'when stat exists' do
        it 'returns the stat value' do
          expect(yearly_record.stat_value('home_runs')).to eq(30)
        end
      end

      context 'when stat does not exist' do
        it 'returns nil' do
          expect(yearly_record.stat_value('nonexistent_stat')).to be_nil
        end
      end
    end

    describe '#has_stat?' do
      context 'when stat exists' do
        it 'returns true' do
          expect(yearly_record.has_stat?('home_runs')).to be true
        end
      end

      context 'when stat does not exist' do
        it 'returns false' do
          expect(yearly_record.has_stat?('nonexistent_stat')).to be false
        end
      end
    end

    describe '#stat_keys' do
      it 'returns array of stat keys' do
        expect(yearly_record.stat_keys).to include('hits', 'at_bats', 'home_runs', 'rbis')
      end
    end

    describe '#current_year?' do
      context 'when year is current year' do
        let(:yearly_record) { create(:yearly_record, year: Time.current.year, sport: sport, player: player, team: team) }

        it 'returns true' do
          expect(yearly_record.current_year?).to be true
        end
      end

      context 'when year is not current year' do
        let(:yearly_record) { create(:yearly_record, year: Time.current.year - 1, sport: sport, player: player, team: team) }

        it 'returns false' do
          expect(yearly_record.current_year?).to be false
        end
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      let(:yearly_record) { build(:yearly_record, year: '2023', sport: sport, player: player, team: team) }

      it 'converts year string to integer' do
        yearly_record.save!
        expect(yearly_record.year).to be_a(Integer)
        expect(yearly_record.year).to eq(2023)
      end
    end
  end
end
