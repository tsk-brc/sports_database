FactoryBot.define do
  factory :sport do
    sequence(:name) { |n| "Sport #{n}" }
    code { 'MLB' }

    trait :mlb do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'MLB')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'Major League Baseball'
          sport.code = 'MLB'
        end
      end
    end

    trait :npb do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'NPB')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'Nippon Professional Baseball'
          sport.code = 'NPB'
        end
      end
    end

    trait :nba do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'NBA')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'National Basketball Association'
          sport.code = 'NBA'
        end
      end
    end

    trait :nfl do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'NFL')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'National Football League'
          sport.code = 'NFL'
        end
      end
    end

    trait :baseball do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'MLB')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'Baseball'
          sport.code = 'MLB'
        end
      end
    end

    trait :basketball do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'NBA')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'Basketball'
          sport.code = 'NBA'
        end
      end
    end

    trait :football do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'NFL')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'Football'
          sport.code = 'NFL'
        end
      end
    end

    trait :tennis do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'ATP')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'Tennis'
          sport.code = 'ATP'
        end
      end
    end

    trait :atp do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'ATP')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'ATP Tour'
          sport.code = 'ATP'
        end
      end
    end

    trait :wta do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'WTA')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'WTA Tour'
          sport.code = 'WTA'
        end
      end
    end

    trait :bleague do
      before(:create) do |sport|
        existing_sport = Sport.find_by(code: 'B.LEAGUE')
        if existing_sport
          sport.id = existing_sport.id
          sport.name = existing_sport.name
          sport.code = existing_sport.code
        else
          sport.name = 'B.LEAGUE'
          sport.code = 'B.LEAGUE'
        end
      end
    end
  end
end
