FactoryBot.define do
  factory :yearly_record do
    association :sport, :baseball
    association :player, factory: :player
    association :team, factory: :team
    year { Time.current.year }
    games_played { 100 }
    stats { { "at_bats" => 500, "hits" => 150, "home_runs" => 30, "rbis" => 100, "runs" => 80 } }
    notes { "Sample season notes" }

    trait :with_basketball_stats do
      association :sport, :basketball
      stats { { "points" => 2000, "rebounds" => 800, "assists" => 400 } }
    end

    trait :with_football_stats do
      association :sport, :football
      stats { { "passing_yards" => 4000, "touchdowns" => 25, "interceptions" => 10 } }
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
