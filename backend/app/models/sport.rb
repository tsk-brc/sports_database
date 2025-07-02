class Sport < ApplicationRecord
  has_many :players, dependent: :destroy
  has_many :teams, dependent: :destroy
  has_many :daily_records, dependent: :destroy
  has_many :yearly_records, dependent: :destroy

  validates :name, presence: true, uniqueness: true
  validates :code, presence: true, uniqueness: true, format: { with: /\A[A-Z](?:[A-Z]+|\.[A-Z]+){1,2}\z/ }

  scope :ordered, -> { order(:name) }
  scope :baseball, -> { where(code: [ 'MLB', 'NPB' ]) }
  scope :basketball, -> { where(code: [ 'NBA', 'B.LEAGUE' ]) }
  scope :football, -> { where(code: [ 'NFL' ]) }

  # 競技ごとの統計フィールド定義
  def stat_fields
    case code
    when 'MLB', 'NPB'
      {
        batting: %w(at_bats hits home_runs rbis runs stolen_bases doubles triples walks strikeouts),
        pitching: %w(innings_pitched hits_allowed runs_allowed earned_runs walks_allowed strikeouts wins losses saves era whip),
      }
    when 'NBA', 'B.LEAGUE'
      {
        offense: %w(points field_goals field_goal_attempts three_pointers three_point_attempts free_throws free_throw_attempts),
        defense: %w(rebounds offensive_rebounds defensive_rebounds assists steals blocks turnovers fouls),
      }
    when 'NFL'
      {
        offense: %w(passing_yards passing_attempts passing_completions passing_touchdowns interceptions rushing_yards rushing_attempts rushing_touchdowns),
        defense: %w(tackles sacks interceptions fumbles_forced fumbles_recovered),
      }
    when 'ATP', 'WTA'
      {
        matches: %w(matches_played matches_won matches_lost win_percentage),
        sets: %w(sets_won sets_lost),
        games: %w(games_won games_lost),
        serving: %w(aces double_faults first_serve_percentage first_serve_points_won second_serve_points_won),
        returning: %w(break_points_converted break_points_faced break_point_conversion_rate),
        games_detail: %w(service_games_won return_games_won),
        tiebreaks: %w(tiebreaks_won tiebreaks_lost),
        achievements: %w(titles finals_reached ranking_points atp_ranking wta_ranking ranking_date),
      }
    else
      {}
    end
  end

  # 競技タイプ判定メソッド
  def baseball?
    [ 'MLB', 'NPB' ].include?(code)
  end

  def basketball?
    [ 'NBA', 'B.LEAGUE' ].include?(code)
  end

  def football?
    [ 'NFL' ].include?(code)
  end

  def tennis?
    [ 'ATP', 'WTA' ].include?(code)
  end

  # 競技ごとの計算メソッド
  def calculate_stats(stats, stat_type)
    case code
    when 'MLB', 'NPB'
      case stat_type
      when 'batting_average'
        return 0.0 if stats['at_bats'].nil? || stats['at_bats'].zero?
        (stats['hits'].to_f / stats['at_bats']).round(3)
      when 'slugging_percentage'
        return 0.0 if stats['at_bats'].nil? || stats['at_bats'].zero?
        total_bases = stats['hits'].to_i + stats['doubles'].to_i + (stats['triples'].to_i * 2) + (stats['home_runs'].to_i * 3)
        (total_bases.to_f / stats['at_bats']).round(3)
      when 'on_base_percentage'
        return 0.0 if stats['at_bats'].nil? || stats['at_bats'].zero?
        plate_appearances = stats['at_bats'].to_i + stats['walks'].to_i
        return 0.0 if plate_appearances.zero?
        ((stats['hits'].to_i + stats['walks'].to_i).to_f / plate_appearances).round(3)
      end
    when 'NBA', 'B.LEAGUE'
      case stat_type
      when 'field_goal_percentage'
        return 0.0 if stats['field_goal_attempts'].nil? || stats['field_goal_attempts'].zero?
        (stats['field_goals'].to_f / stats['field_goal_attempts']).round(3)
      when 'three_point_percentage'
        return 0.0 if stats['three_point_attempts'].nil? || stats['three_point_attempts'].zero?
        (stats['three_pointers'].to_f / stats['three_point_attempts']).round(3)
      when 'free_throw_percentage'
        return 0.0 if stats['free_throw_attempts'].nil? || stats['free_throw_attempts'].zero?
        (stats['free_throws'].to_f / stats['free_throw_attempts']).round(3)
      end
    when 'NFL'
      case stat_type
      when 'completion_percentage'
        return 0.0 if stats['passing_attempts'].nil? || stats['passing_attempts'].zero?
        (stats['passing_completions'].to_f / stats['passing_attempts']).round(3)
      when 'passer_rating'
        # 簡略化したパサー評価
        return 0.0 if stats['passing_attempts'].nil? || stats['passing_attempts'].zero?
        yards_per_attempt = stats['passing_yards'].to_f / stats['passing_attempts']
        completion_pct = stats['passing_completions'].to_f / stats['passing_attempts']
        td_pct = stats['passing_touchdowns'].to_f / stats['passing_attempts']
        int_pct = stats['interceptions'].to_f / stats['passing_attempts']

        ((yards_per_attempt * 0.25) + (completion_pct * 100) + (td_pct * 20) - (int_pct * 25)).round(1)
      end
    when 'ATP', 'WTA'
      case stat_type
      when 'win_percentage'
        return 0.0 if stats['matches_played'].nil? || stats['matches_played'].zero?
        (stats['matches_won'].to_f / stats['matches_played'] * 100).round(1)
      when 'break_point_conversion_rate'
        return 0.0 if stats['break_points_faced'].nil? || stats['break_points_faced'].zero?
        (stats['break_points_converted'].to_f / stats['break_points_faced'] * 100).round(1)
      when 'first_serve_percentage'
        return 0.0 if stats['first_serve_points_won'].nil? || stats['second_serve_points_won'].nil?
        total_serves = stats['first_serve_points_won'].to_i + stats['second_serve_points_won'].to_i
        return 0.0 if total_serves.zero?
        (stats['first_serve_points_won'].to_f / total_serves * 100).round(1)
      end
    end
  end
end
