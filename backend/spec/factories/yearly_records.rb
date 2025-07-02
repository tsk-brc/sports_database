FactoryBot.define do
  factory :yearly_record do
    association :player
    association :team
    association :sport
    year { Time.current.year }
    games_played { 0 }
    stats { {} }

    before(:create) do |record|
      start_date = Date.new(record.year, 1, 1)
      FactoryBot.create(:player_team, player: record.player, team: record.team, start_date: start_date, end_date: nil) unless PlayerTeam.exists?(player: record.player, team: record.team)
    end

    after(:build) do |record|
      # Set sport-specific default stats only if stats is empty
      if record.stats.empty?
        case record.sport&.code
        when 'MLB', 'NPB'
          record.stats = { 'at_bats' => 100, 'hits' => 30 }
        when 'NBA', 'B.LEAGUE'
          record.stats = { 'points' => 500, 'rebounds' => 100 }
        when 'NFL'
          record.stats = { 'passing_yards' => 2000, 'passing_touchdowns' => 15 }
        when 'ATP', 'WTA'
          record.stats = { 'matches_played' => 20, 'matches_won' => 15 }
        else
          record.stats = { 'games_played' => 10 }
        end
      end
    end

    trait :with_basketball_stats do
      association :sport, :basketball
      stats { { "points" => 2000, "rebounds" => 800, "assists" => 400 } }
    end

    trait :with_football_stats do
      association :sport, :football
      stats { { "passing_yards" => 4000, "passing_touchdowns" => 25, "interceptions" => 10 } }
    end

    trait :with_baseball_stats do
      association :sport, :baseball
      stats { { "at_bats" => 500, "hits" => 150, "home_runs" => 30 } }
    end

    trait :last_year do
      year { Time.current.year - 1 }
    end

    trait :five_years_ago do
      year { Time.current.year - 5 }
    end
  end
end
