FactoryBot.define do
  factory :player_team do
    association :player
    association :team
    start_date { 1.year.ago.to_date }
    end_date { nil }

    trait :current do
      start_date { 1.year.ago.to_date }
      end_date { nil }
    end

    trait :past do
      start_date { 2.years.ago.to_date }
      end_date { 1.year.ago.to_date }
    end

    trait :future do
      start_date { 1.month.from_now.to_date }
      end_date { nil }
    end
  end
end
