class DailyRecord < ApplicationRecord
  belongs_to :player
  belongs_to :team
  belongs_to :sport

  validates :game_date, presence: true
  validates :stats, presence: true
  validates :player_id, uniqueness: { scope: [ :team_id, :sport_id, :game_date ] }
  validate :player_must_be_on_team_at_game_date
  validate :stats_must_match_sport

  scope :by_date_range, ->(start_date, end_date) { where(game_date: start_date..end_date) }
  scope :by_player, ->(player_id) { where(player_id: player_id) }
  scope :by_team, ->(team_id) { where(team_id: team_id) }
  scope :by_sport, ->(sport_id) { where(sport_id: sport_id) }
  scope :recent, -> { where(game_date: 7.days.ago..).order(game_date: :desc) }
  scope :by_date, ->(date) { where(game_date: date) }

  # 統計値の取得
  def stat_value(key)
    stats[key.to_s]
  end

  def has_stat?(key)
    stats.key?(key.to_s)
  end

  def stat_keys
    stats.keys
  end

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

  def tennis_stats
    return {} unless sport.tennis?
    stats.slice(*sport.stat_fields.values.flatten)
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

  before_save :convert_date_string

  private

  def player_must_be_on_team_at_game_date
    return unless player_id && team_id && game_date

    player_team = PlayerTeam.where(player_id: player_id, team_id: team_id)
                           .where('start_date <= ? AND (end_date IS NULL OR end_date >= ?)', game_date, game_date)

    errors.add(:base, '試合日時点で選手がそのチームに所属していません') unless player_team.exists?
  end

  def stats_must_match_sport
    return unless sport && stats.present?

    valid_fields = sport.stat_fields.values.flatten
    invalid_fields = stats.keys - valid_fields

    errors.add(:stats, "競技 #{sport.name} では以下のフィールドは無効です: #{invalid_fields.join(', ')}") if invalid_fields.any?
  end

  def convert_date_string
    self.game_date = game_date.to_date if game_date.is_a?(String)
  end
end
