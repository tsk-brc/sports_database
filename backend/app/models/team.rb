class Team < ApplicationRecord
  belongs_to :sport
  # アソシエーション
  has_many :player_teams, dependent: :destroy
  has_many :players, through: :player_teams
  has_many :daily_records, dependent: :destroy
  has_many :yearly_records, dependent: :destroy

  # バリデーション
  validates :name, presence: true
  validates :name, uniqueness: { scope: :sport_id }
  validates :conference, presence: true
  validates :division, presence: true
  validates :founded_year, numericality: { greater_than: 1800, less_than_or_equal_to: Time.current.year }, allow_nil: true

  # スコープ
  scope :by_sport, ->(sport_id) { where(sport_id: sport_id) }
  scope :by_conference, ->(conference) { where(conference: conference) }
  scope :by_division, ->(division) { where(division: division) }
  scope :active, -> { joins(:player_teams).where('player_teams.end_date IS NULL OR player_teams.end_date >= ?', Time.current).distinct }
  scope :ordered, -> { order(:conference, :division, :name) }

  # メソッド
  def full_name
    "#{name}"
  end

  def current_players
    players.joins(:player_teams).where('player_teams.end_date IS NULL OR player_teams.end_date >= ?', Time.current).distinct
  end

  def player_count
    current_players.count
  end

  def players_in_year(year)
    players.joins(:player_teams).where('YEAR(player_teams.start_date) <= ? AND (player_teams.end_date IS NULL OR YEAR(player_teams.end_date) >= ?)', year, year).distinct
  end

  def team_stats(year = nil)
    if year
      yearly_records.where(year: year).sum(:stats)
    else
      yearly_records.sum(:stats)
    end
  end

  def roster_size
    current_players.count
  end

  def team_age
    return nil unless founded_year
    Time.current.year - founded_year
  end

  before_save :strip_name_whitespace

  private

  def strip_name_whitespace
    self.name = name.strip if name.present?
  end
end
