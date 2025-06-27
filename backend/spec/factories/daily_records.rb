FactoryBot.define do
  factory :daily_record do
    association :sport, :baseball
    association :player, factory: :player
    association :team, factory: :team
    game_date { Time.current }
    stats { { "at_bats" => 4, "hits" => 2, "home_runs" => 1, "rbis" => 2, "runs" => 1 } }
    notes { "Sample game notes" }

    trait :with_basketball_stats do
      association :sport, :basketball
      stats { { "points" => 25, "rebounds" => 10, "assists" => 5 } }
    end

    trait :with_football_stats do
      association :sport, :football
      stats { { "passing_yards" => 300, "touchdowns" => 2, "interceptions" => 0 } }
    end

    trait :with_baseball_stats do
      association :sport, :baseball
      stats { { "at_bats" => 4, "hits" => 2, "home_runs" => 1 } }
    end

    trait :today do
      game_date { Time.current }
    end

    trait :yesterday do
      game_date { 1.day.ago.to_date }
    end

    trait :last_week do
      game_date { 1.week.ago.to_date }
    end

    trait :baseball_stats do
      stats { { 'hits' => 2, 'runs' => 1, 'rbis' => 1, 'stolen_bases' => 0 } }
    end

    trait :basketball_stats do
      stats { { 'points' => 25, 'rebounds' => 8, 'assists' => 6, 'steals' => 2 } }
    end

    trait :football_stats do
      stats { { 'passing_yards' => 300, 'touchdowns' => 3, 'interceptions' => 0 } }
    end
  end
end
