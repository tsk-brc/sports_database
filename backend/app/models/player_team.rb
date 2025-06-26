class PlayerTeam < ApplicationRecord
  belongs_to :player
  belongs_to :team

  validates :start_date, presence: true
  validates :end_date, comparison: { greater_than: :start_date }, allow_nil: true
  validate :no_overlapping_periods
  validate :player_and_team_same_sport

  scope :current, -> { where('end_date IS NULL OR end_date >= ?', Date.current) }
  scope :by_date_range, ->(start_date, end_date) { where('start_date <= ? AND (end_date IS NULL OR end_date >= ?)', end_date, start_date) }

  def active?
    end_date.nil? || end_date >= Date.current
  end

  def duration_days
    end_date ? (end_date - start_date).to_i : (Date.current - start_date).to_i
  end

  def duration_years
    (duration_days / 365.25).round(1)
  end

  private

  def no_overlapping_periods
    return unless player_id && team_id && start_date

    overlapping = PlayerTeam.where(player_id: player_id, team_id: team_id)
                           .where.not(id: id)
                           .where('(start_date <= ? AND (end_date IS NULL OR end_date >= ?)) OR (start_date <= ? AND (end_date IS NULL OR end_date >= ?))', 
                                   start_date, start_date, end_date, end_date)

    if overlapping.exists?
      errors.add(:base, '同じ選手・チームの組み合わせで期間が重複する記録が既に存在します')
    end
  end

  def player_and_team_same_sport
    return unless player && team

    if player.sport_id != team.sport_id
      errors.add(:base, '選手とチームは同じ競技に所属している必要があります')
    end
  end
end
