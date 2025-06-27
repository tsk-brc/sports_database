FactoryBot.define do
  factory :sport do
    sequence(:name) { |n| "Sport #{n}" }
    code { 'SP' }

    after(:build) do |sport|
      existing = Sport.find_by(code: sport.code)
      if existing
        sport.id = existing.id
        sport.name = existing.name
      end
    end

    trait :mlb do
      sequence(:name) { |n| "Major League Baseball #{n}" }
      code { 'MLB' }
    end

    trait :npb do
      sequence(:name) { |n| "Nippon Professional Baseball #{n}" }
      code { 'NPB' }
    end

    trait :nba do
      sequence(:name) { |n| "National Basketball Association #{n}" }
      code { 'NBA' }
    end

    trait :nfl do
      sequence(:name) { |n| "National Football League #{n}" }
      code { 'NFL' }
    end

    trait :baseball do
      sequence(:name) { |n| "Baseball #{n}" }
      code { 'MLB' }
    end

    trait :basketball do
      sequence(:name) { |n| "Basketball #{n}" }
      code { 'NBA' }
    end

    trait :football do
      sequence(:name) { |n| "Football #{n}" }
      code { 'NFL' }
    end
  end
end
