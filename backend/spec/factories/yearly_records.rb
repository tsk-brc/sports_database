FactoryBot.define do
  factory :yearly_record do
    association :player
    association :team
    association :sport
    year { Time.current.year }
    games_played { 0 }
    stats { {} }

    after(:build) do |record|
      unless PlayerTeam.exists?(player: record.player, team: record.team)
        FactoryBot.create(:player_team, player: record.player, team: record.team, start_date: Time.current.beginning_of_year, end_date: nil)
      end
    end

    trait :with_basketball_stats do
      association :sport, :basketball
      stats { { "points" => 2000, "rebounds" => 800, "assists" => 400 } }
    end

    trait :with_football_stats do
      association :sport, :football
      stats { { "passing_yards" => 4000, "touchdowns" => 25, "interceptions" => 10 } }
    end

    trait :with_baseball_stats do
      association :sport, :baseball
      stats { { "at_bats" => 500, "hits" => 150, "home_runs" => 30 } }
    end

    trait :last_year do
      year { Time.current.year - 1 }
    end

    trait :five_years_ago do
      year { Time.current.year - 5 }
    end
  end
end
