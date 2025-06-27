require 'rails_helper'

RSpec.describe PlayerTeam, type: :model do
  let(:sport) { create(:sport, :mlb) }
  let(:player) { create(:player, sport: sport) }
  let(:team) { create(:team, sport: sport) }
  let(:player2) { create(:player, sport: sport) }
  let(:team2) { create(:team, sport: sport) }

  describe 'validations' do
    subject { build(:player_team, player: player, team: team) }

    it { is_expected.to belong_to(:player) }
    it { is_expected.to belong_to(:team) }
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_uniqueness_of(:player_id).scoped_to(:team_id, :start_date) }
  end

  describe 'associations' do
    it { is_expected.to belong_to(:player) }
    it { is_expected.to belong_to(:team) }
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:player_team, player: player, team: team)).to be_valid
    end
  end

  describe 'scopes' do
    before do
      @current = create(:player_team, end_date: nil, player: player, team: team)
      @past = create(:player_team, start_date: 3.months.ago, end_date: 1.month.ago, player: player2, team: team2)
      @future = create(:player_team, end_date: 1.month.from_now, player: player, team: team2)
    end

    describe '.current' do
      it 'returns current associations' do
        expect(described_class.current).to include(@current, @future)
        expect(described_class.current).not_to include(@past)
      end
    end

    describe '.past' do
      it 'returns past associations' do
        expect(described_class.past).to include(@past)
        expect(described_class.past).not_to include(@current, @future)
      end
    end

    describe '.by_date' do
      it 'returns associations active on the specified date' do
        target_date = 2.weeks.ago.to_date
        @current.update!(start_date: 1.month.ago.to_date)
        expect(described_class.by_date(target_date)).to include(@current)
        expect(described_class.by_date(target_date)).not_to include(@future, @past)
      end
    end
  end

  describe 'instance methods' do
    before do
      @nil_end = create(:player_team, end_date: nil, player: player, team: team)
      @future_end = create(:player_team, end_date: 1.month.from_now, player: player2, team: team2)
      @past_end = create(:player_team, start_date: 3.months.ago, end_date: 1.month.ago, player: player, team: team2)
      @nil_duration = create(:player_team, start_date: 30.days.ago, end_date: nil, player: player, team: team)
      @set_duration = create(:player_team, start_date: 30.days.ago, end_date: 10.days.ago, player: player2, team: team2)
    end

    describe '#current?' do
      context 'when end_date is nil' do
        it 'returns true' do
          expect(@nil_end.current?).to be true
        end
      end

      context 'when end_date is in the future' do
        it 'returns true' do
          expect(@future_end.current?).to be true
        end
      end

      context 'when end_date is in the past' do
        it 'returns false' do
          expect(@past_end.current?).to be false
        end
      end
    end

    describe '#duration_days' do
      context 'when end_date is nil' do
        it 'calculates duration from start_date to today' do
          expect(@nil_duration.duration_days).to be >= 30
        end
      end

      context 'when end_date is set' do
        it 'calculates duration from start_date to end_date' do
          expect(@set_duration.duration_days).to eq(20)
        end
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      it 'converts date strings to Date objects' do
        player_team = build(:player_team, start_date: '2023-01-01', end_date: '2023-12-31', player: player, team: team)
        player_team.save!
        expect(player_team.start_date).to be_a(Date)
        expect(player_team.end_date).to be_a(Date)
        expect(player_team.start_date).to eq(Date.parse('2023-01-01'))
        expect(player_team.end_date).to eq(Date.parse('2023-12-31'))
      end
    end
  end
end
