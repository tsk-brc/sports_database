class Player < ApplicationRecord
  belongs_to :sport
  # アソシエーション
  has_many :player_teams, dependent: :destroy
  has_many :teams, through: :player_teams
  has_many :daily_records, dependent: :destroy
  has_many :yearly_records, dependent: :destroy

  # バリデーション
  validates :name, presence: true
  validates :name, uniqueness: { scope: [ :sport_id, :player_identifier ] }
  validates :birth_date, presence: true
  validates :position, presence: true
  validates :height, numericality: { greater_than: 0 }, allow_nil: true
  validates :weight, numericality: { greater_than: 0 }, allow_nil: true

  # スコープ
  scope :by_sport, ->(sport_id) { where(sport_id: sport_id) }
  scope :by_position, ->(position) { where(position: position) }
  scope :by_identifier, ->(identifier) { where(player_identifier: identifier) }
  scope :active, -> { joins(:player_teams).where('player_teams.end_date IS NULL OR player_teams.end_date >= ?', Time.current).distinct }
  scope :ordered, -> { order(:name) }

  # メソッド
  def current_team
    # 既にeager loadedされている場合はそれを使用
    if player_teams.loaded?
      current_player_team = player_teams.find { |pt| pt.current? }
      return current_player_team&.team
    end

    # そうでなければクエリを実行
    player_teams.joins(:team).where('player_teams.end_date IS NULL OR player_teams.end_date >= ?', Time.current).first&.team
  end

  def age
    return unless birth_date
    today = Time.current
    age = today.year - birth_date.year
    age -= 1 if today < birth_date + age.years
    age
  end

  def career_batting_average
    total_hits = yearly_records.sum(:hits)
    total_at_bats = yearly_records.sum(:at_bats)
    return 0.0 if total_at_bats.zero?
    (total_hits.to_f / total_at_bats).round(3)
  end

  def career_stats
    yearly_records.group(:year).sum(:stats)
  end

  def season_stats(year)
    yearly_records.find_by(year: year)&.stats || {}
  end

  def game_stats(date)
    daily_records.find_by(game_date: date)&.stats || {}
  end

  # 競技ごとの統計計算
  def calculate_stat(stat_type, year = nil)
    if year
      stats = season_stats(year)
    else
      stats = career_stats.values.reduce({}) { |acc, stat| acc.merge(stat) { |k, v1, v2| v1.to_i + v2.to_i } }
    end

    sport.calculate_stats(stats, stat_type)
  end

  # 同じ選手の他のスポーツでの記録を取得
  def related_players
    return [] unless player_identifier
    Player.where(player_identifier: player_identifier).where.not(id: id).includes(:sport)
  end

  # 全スポーツでの通算成績を取得（最適化版）
  def cross_sport_career_stats
    return {} unless player_identifier

    # 一度のクエリで関連する選手とその年次記録を取得
    related_players_with_records = Player.where(player_identifier: player_identifier)
                                        .includes(:sport, yearly_records: :sport)

    stats = {}

    related_players_with_records.each do |player|
      player.yearly_records.each do |record|
        year = record.year
        stats[year] ||= {}
        stats[year][player.sport.name] = record.stats
      end
    end

    stats
  end

  before_save :strip_name_whitespace

  private

  def strip_name_whitespace
    self.name = name.strip if name.present?
  end
end
