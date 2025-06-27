FactoryBot.define do
  factory :player do
    sequence(:name) { |n| "Player #{n}" }
    position { 'Pitcher' }
    birth_date { 25.years.ago.to_date }
    height { 180 }
    weight { 80 }
    association :sport

    trait :mlb do
      association :sport, :mlb
      position { 'Pitcher' }
    end

    trait :npb do
      association :sport, :npb
      position { '投手' }
    end

    trait :nba do
      association :sport, :nba
      position { 'Point Guard' }
    end

    trait :nfl do
      association :sport, :nfl
      position { 'Quarterback' }
    end
  end
end
