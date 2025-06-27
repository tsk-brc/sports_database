require 'rails_helper'

RSpec.describe DailyRecord, type: :model do
  let(:sport) { create(:sport, :mlb) }
  let(:player) { create(:player, sport: sport) }
  let(:team) { create(:team, sport: sport) }

  before do
    create(:player_team, player: player, team: team, start_date: Date.new(2020, 1, 1), end_date: Date.new(2030, 12, 31))
  end

  describe 'validations' do
    subject { build(:daily_record, sport: sport, player: player, team: team) }

    it { is_expected.to belong_to(:player) }
    it { is_expected.to belong_to(:team) }
    it { is_expected.to belong_to(:sport) }
    it { is_expected.to validate_presence_of(:game_date) }
    it { is_expected.to validate_presence_of(:stats) }
    it { is_expected.to validate_uniqueness_of(:player_id).scoped_to(:team_id, :sport_id, :game_date) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:player) }
    it { is_expected.to belong_to(:team) }
    it { is_expected.to belong_to(:sport) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:daily_record, sport: sport, player: player, team: team)).to be_valid
    end
  end

  describe 'scopes' do
    let(:recent_record) { create(:daily_record, game_date: 3.days.ago, sport: sport, player: player, team: team) }
    let(:old_record) { create(:daily_record, game_date: 10.days.ago, sport: sport, player: player, team: team) }

    before do
      recent_record
      old_record
    end

    describe '.recent' do
      it 'returns records from the last 7 days' do
        expect(described_class.recent).to include(recent_record)
        expect(described_class.recent).not_to include(old_record)
      end
    end

    describe '.by_date' do
      it 'returns records for the specified date' do
        expect(described_class.by_date(3.days.ago.to_date)).to include(recent_record)
        expect(described_class.by_date(10.days.ago.to_date)).to include(old_record)
      end
    end

    describe '.by_date_range' do
      it 'returns records within the specified date range' do
        start_date = 5.days.ago.to_date
        end_date = 2.days.ago.to_date
        expect(described_class.by_date_range(start_date, end_date)).to include(recent_record)
        expect(described_class.by_date_range(start_date, end_date)).not_to include(old_record)
      end
    end
  end

  describe 'instance methods' do
    let(:daily_record) { create(:daily_record, sport: sport, player: player, team: team) }

    describe '#stat_value' do
      context 'when stat exists' do
        it 'returns the stat value' do
          expect(daily_record.stat_value('hits')).to eq(2)
        end
      end

      context 'when stat does not exist' do
        it 'returns nil' do
          expect(daily_record.stat_value('nonexistent_stat')).to be_nil
        end
      end
    end

    describe '#has_stat?' do
      context 'when stat exists' do
        it 'returns true' do
          expect(daily_record.has_stat?('hits')).to be true
        end
      end

      context 'when stat does not exist' do
        it 'returns false' do
          expect(daily_record.has_stat?('nonexistent_stat')).to be false
        end
      end
    end

    describe '#stat_keys' do
      it 'returns array of stat keys' do
        expect(daily_record.stat_keys).to include('hits', 'runs', 'rbis')
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      it 'converts date string to Date object' do
        daily_record = build(:daily_record, game_date: '2023-05-15', sport: sport, player: player, team: team)
        daily_record.save!
        expect(daily_record.game_date).to be_a(Date)
        expect(daily_record.game_date).to eq(Date.parse('2023-05-15'))
      end
    end
  end
end
