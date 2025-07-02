FactoryBot.define do
  factory :sport do
    sequence(:name) { |n| "Sport #{n}" }
    code { 'MLB' }

    trait :mlb do
      name { 'Major League Baseball' }
      code { 'MLB' }
    end

    trait :npb do
      name { 'Nippon Professional Baseball' }
      code { 'NPB' }
    end

    trait :nba do
      name { 'National Basketball Association' }
      code { 'NBA' }
    end

    trait :nfl do
      name { 'National Football League' }
      code { 'NFL' }
    end

    trait :baseball do
      name { 'Baseball' }
      code { 'MLB' }
    end

    trait :basketball do
      name { 'Basketball' }
      code { 'NBA' }
    end

    trait :football do
      name { 'Football' }
      code { 'NFL' }
    end

    trait :tennis do
      name { 'Tennis' }
      code { 'ATP' }
    end

    trait :atp do
      name { 'ATP Tour' }
      code { 'ATP' }
    end

    trait :wta do
      name { 'WTA Tour' }
      code { 'WTA' }
    end

    trait :bleague do
      name { 'B.LEAGUE' }
      code { 'B.LEAGUE' }
    end
  end
end
