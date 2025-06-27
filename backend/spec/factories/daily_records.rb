FactoryBot.define do
  factory :daily_record do
    association :player
    association :sport
    record_date { Time.zone.today }
    stats { { 'hits' => 2, 'runs' => 1, 'rbis' => 1 } }

    trait :today do
      record_date { Time.zone.today }
    end

    trait :yesterday do
      record_date { 1.day.ago.to_date }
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