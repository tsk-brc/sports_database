FactoryBot.define do
  factory :yearly_record do
    association :player
    association :sport
    year { Time.current.year }
    stats { { 'home_runs' => 30, 'rbis' => 100, 'batting_average' => 0.280 } }

    trait :current_year do
      year { Time.current.year }
    end

    trait :last_year do
      year { Time.current.year - 1 }
    end

    trait :baseball_stats do
      stats { { 'home_runs' => 30, 'rbis' => 100, 'batting_average' => 0.280, 'stolen_bases' => 15 } }
    end

    trait :basketball_stats do
      stats { { 'points_per_game' => 25.5, 'rebounds_per_game' => 8.2, 'assists_per_game' => 6.8 } }
    end

    trait :football_stats do
      stats { { 'passing_yards' => 4500, 'touchdowns' => 35, 'interceptions' => 8 } }
    end
  end
end 