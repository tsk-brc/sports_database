FactoryBot.define do
  factory :sport do
    sequence(:name) { |n| "Sport #{n}" }
    sequence(:code) { |n| ("SP" + (65 + n % 26).chr + (65 + (n / 26) % 26).chr)[0, 4] }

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
  end
end
