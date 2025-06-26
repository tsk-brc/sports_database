class YearlyRecord < ApplicationRecord
  belongs_to :player
  belongs_to :team
  belongs_to :sport

  validates :year, presence: true, numericality: { greater_than: 1800, less_than_or_equal_to: Date.current.year }
  validates :games_played, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :stats, presence: true
  validate :player_must_be_on_team_in_year
  validate :unique_player_team_sport_year
  validate :stats_must_match_sport

  scope :by_year, ->(year) { where(year: year) }
  scope :by_player, ->(player_id) { where(player_id: player_id) }
  scope :by_team, ->(team_id) { where(team_id: team_id) }
  scope :by_sport, ->(sport_id) { where(sport_id: sport_id) }
  scope :recent, -> { order(year: :desc) }

  # 競技ごとの統計アクセサ
  def batting_stats
    return {} unless sport.code == 'MLB'
    stats.slice(*sport.stat_fields[:batting])
  end

  def pitching_stats
    return {} unless sport.code == 'MLB'
    stats.slice(*sport.stat_fields[:pitching])
  end

  def basketball_stats
    return {} unless sport.code == 'NBA'
    stats.slice(*sport.stat_fields[:offense], *sport.stat_fields[:defense])
  end

  def football_stats
    return {} unless sport.code == 'NFL'
    stats.slice(*sport.stat_fields[:offense], *sport.stat_fields[:defense])
  end

  # 統計値の取得
  def get_stat(key)
    stats[key.to_s]
  end

  def set_stat(key, value)
    stats[key.to_s] = value
  end

  # 競技ごとの計算メソッド
  def calculate_stat(stat_type)
    sport.calculate_stats(stats, stat_type)
  end

  # 年間平均の計算
  def average_stat(stat_key)
    return 0.0 if games_played.nil? || games_played.zero?
    stat_value = get_stat(stat_key)
    return 0.0 if stat_value.nil?
    (stat_value.to_f / games_played).round(2)
  end

  private

  def player_must_be_on_team_in_year
    return unless player_id && team_id && year

    player_team = PlayerTeam.where(player_id: player_id, team_id: team_id)
                           .where('YEAR(start_date) <= ? AND (end_date IS NULL OR YEAR(end_date) >= ?)', year, year)

    unless player_team.exists?
      errors.add(:base, '指定年の時点で選手がそのチームに所属していません')
    end
  end

  def unique_player_team_sport_year
    return unless player_id && team_id && sport_id && year

    existing_record = YearlyRecord.where(player_id: player_id, team_id: team_id, sport_id: sport_id, year: year)
                                 .where.not(id: id)

    if existing_record.exists?
      errors.add(:base, '同じ選手・チーム・競技・年の組み合わせの記録が既に存在します')
    end
  end

  def stats_must_match_sport
    return unless sport && stats.present?

    valid_fields = sport.stat_fields.values.flatten
    invalid_fields = stats.keys - valid_fields

    if invalid_fields.any?
      errors.add(:stats, "競技 #{sport.name} では以下のフィールドは無効です: #{invalid_fields.join(', ')}")
    end
  end
end
