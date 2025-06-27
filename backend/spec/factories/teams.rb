FactoryBot.define do
  factory :team do
    sequence(:name) { |n| "Team #{n}" }
    league { 'Major League Baseball' }
    city { 'New York' }
    conference { 'American League' }
    division { 'East' }
    association :sport

    trait :mlb do
      association :sport, :mlb
      league { 'Major League Baseball' }
      city { 'New York' }
      conference { 'American League' }
      division { 'East' }
    end

    trait :npb do
      association :sport, :npb
      league { 'Nippon Professional Baseball' }
      city { 'Tokyo' }
      conference { 'Central League' }
      division { 'Central' }
    end

    trait :nba do
      association :sport, :nba
      league { 'National Basketball Association' }
      city { 'Los Angeles' }
      conference { 'Western Conference' }
      division { 'Pacific' }
    end

    trait :nfl do
      association :sport, :nfl
      league { 'National Football League' }
      city { 'New York' }
      conference { 'AFC' }
      division { 'East' }
    end
  end
end 