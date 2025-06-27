FactoryBot.define do
  factory :player_team do
    association :player
    association :team
    start_date { Time.current }
    end_date { nil }

    trait :with_end_date do
      end_date { 1.year.from_now.to_date }
    end

    trait :past do
      start_date { 2.years.ago.to_date }
      end_date { 1.year.ago.to_date }
    end

    trait :future do
      start_date { 1.year.from_now.to_date }
      end_date { 2.years.from_now.to_date }
    end
  end
end
