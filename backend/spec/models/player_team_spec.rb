require 'rails_helper'

RSpec.describe PlayerTeam, type: :model do
  describe 'validations' do
    subject { build(:player_team) }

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
      expect(build(:player_team)).to be_valid
    end
  end

  describe 'scopes' do
    let!(:current_association) { create(:player_team, end_date: nil) }
    let!(:past_association) { create(:player_team, end_date: 1.month.ago) }
    let!(:future_association) { create(:player_team, end_date: 1.month.from_now) }

    describe '.current' do
      it 'returns current associations' do
        expect(described_class.current).to include(current_association)
        expect(described_class.current).to include(future_association)
        expect(described_class.current).not_to include(past_association)
      end
    end

    describe '.past' do
      it 'returns past associations' do
        expect(described_class.past).to include(past_association)
        expect(described_class.past).not_to include(current_association)
        expect(described_class.past).not_to include(future_association)
      end
    end

    describe '.by_date' do
      it 'returns associations active on the specified date' do
        target_date = 2.weeks.ago.to_date
        expect(described_class.by_date(target_date)).to include(current_association)
        expect(described_class.by_date(target_date)).to include(future_association)
        expect(described_class.by_date(target_date)).not_to include(past_association)
      end
    end
  end

  describe 'instance methods' do
    describe '#current?' do
      context 'when end_date is nil' do
        let(:player_team) { create(:player_team, end_date: nil) }

        it 'returns true' do
          expect(player_team.current?).to be true
        end
      end

      context 'when end_date is in the future' do
        let(:player_team) { create(:player_team, end_date: 1.month.from_now) }

        it 'returns true' do
          expect(player_team.current?).to be true
        end
      end

      context 'when end_date is in the past' do
        let(:player_team) { create(:player_team, end_date: 1.month.ago) }

        it 'returns false' do
          expect(player_team.current?).to be false
        end
      end
    end

    describe '#duration_days' do
      context 'when end_date is nil' do
        let(:player_team) { create(:player_team, start_date: 30.days.ago, end_date: nil) }

        it 'calculates duration from start_date to today' do
          expect(player_team.duration_days).to be >= 30
        end
      end

      context 'when end_date is set' do
        let(:player_team) { create(:player_team, start_date: 30.days.ago, end_date: 10.days.ago) }

        it 'calculates duration from start_date to end_date' do
          expect(player_team.duration_days).to eq(20)
        end
      end
    end
  end

  describe 'callbacks' do
    describe 'before_save' do
      it 'converts date strings to Date objects' do
        player_team = build(:player_team, start_date: '2023-01-01', end_date: '2023-12-31')
        player_team.save!
        expect(player_team.start_date).to be_a(Date)
        expect(player_team.end_date).to be_a(Date)
        expect(player_team.start_date).to eq(Date.parse('2023-01-01'))
        expect(player_team.end_date).to eq(Date.parse('2023-12-31'))
      end
    end
  end
end
