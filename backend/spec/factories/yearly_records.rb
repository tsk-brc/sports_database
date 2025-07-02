FactoryBot.define do
  factory :yearly_record do
    association :player
    association :team
    association :sport
    year { Time.current.year }
    games_played { 0 }
    stats { {} }

    before(:create) do |record|
      # Ensure player and team are from the same sport by creating new associations if needed
      # This avoids mutating existing records and maintains test isolation
      record.player = FactoryBot.create(:player, sport: record.sport) unless record.player.sport_id == record.sport.id

      record.team = FactoryBot.create(:team, sport: record.sport) unless record.team.sport_id == record.sport.id

      # Check if there's an active PlayerTeam for this year
      start_date = Date.new(record.year, 1, 1)
      end_date = Date.new(record.year, 12, 31)

      existing_player_team = PlayerTeam.where(player: record.player, team: record.team)
        .where('start_date <= ? AND (end_date IS NULL OR end_date >= ?)', start_date, end_date)
        .first

      unless existing_player_team
        # Create a new PlayerTeam that covers the entire year
        FactoryBot.create(:player_team,
          player: record.player,
          team: record.team,
          start_date: start_date,
          end_date: nil
        )
      end
    end

    after(:build) do |record|
      # Set sport-specific default stats only if stats is empty
      if record.stats.empty?
        case record.sport&.code
        when 'MLB', 'NPB'
          record.stats = { 'at_bats' => 100, 'hits' => 30 }
        when 'NBA', 'B.LEAGUE'
          record.stats = { 'points' => 500, 'rebounds' => 100 }
        when 'NFL'
          record.stats = { 'passing_yards' => 2000, 'passing_touchdowns' => 15 }
        when 'ATP', 'WTA'
          record.stats = { 'matches_played' => 20, 'matches_won' => 15 }
        else
          record.stats = { 'games_played' => 10 }
        end
      end
    end

    trait :with_basketball_stats do
      association :sport, :basketball
      stats { { "points" => 2000, "rebounds" => 800, "assists" => 400 } }

      after(:build) do |record|
        # Ensure player and team are from the same sport by creating new associations if needed
        record.player = FactoryBot.create(:player, sport: record.sport) unless record.player.sport_id == record.sport.id

        record.team = FactoryBot.create(:team, sport: record.sport) unless record.team.sport_id == record.sport.id
      end
    end

    trait :with_football_stats do
      association :sport, :football
      stats { { "passing_yards" => 4000, "passing_touchdowns" => 25, "interceptions" => 10 } }

      after(:build) do |record|
        # Ensure player and team are from the same sport by creating new associations if needed
        record.player = FactoryBot.create(:player, sport: record.sport) unless record.player.sport_id == record.sport.id

        record.team = FactoryBot.create(:team, sport: record.sport) unless record.team.sport_id == record.sport.id
      end
    end

    trait :with_baseball_stats do
      association :sport, :baseball
      stats { { "at_bats" => 500, "hits" => 150, "home_runs" => 30 } }

      after(:build) do |record|
        # Ensure player and team are from the same sport by creating new associations if needed
        record.player = FactoryBot.create(:player, sport: record.sport) unless record.player.sport_id == record.sport.id

        record.team = FactoryBot.create(:team, sport: record.sport) unless record.team.sport_id == record.sport.id
      end
    end

    trait :last_year do
      year { Time.current.year - 1 }
    end

    trait :five_years_ago do
      year { Time.current.year - 5 }
    end
  end
end
