# NFLの年次記録を追加するスクリプト
Rails.logger.debug "Adding NFL yearly records..."

nfl = Sport.find_by(code: 'NFL')

# まず、NFL選手のチーム所属を更新
nfl_player = Player.find_by(name: 'Tom Brady', sport: nfl)
nfl_team = Team.find_by(name: 'Tampa Bay Buccaneers', sport: nfl)
if nfl_player && nfl_team
  PlayerTeam.where(player: nfl_player).destroy_all
  PlayerTeam.create!(
    player: nfl_player,
    team: nfl_team,
    start_date: '2020-03-20',
    end_date: nil
  )
  Rails.logger.debug "Updated Tom Brady team association"
end

nfl_mahomes = Player.find_by(name: 'Patrick Mahomes', sport: nfl)
nfl_chiefs = Team.find_by(name: 'Kansas City Chiefs', sport: nfl)
if nfl_mahomes && nfl_chiefs
  PlayerTeam.where(player: nfl_mahomes).destroy_all
  PlayerTeam.create!(
    player: nfl_mahomes,
    team: nfl_chiefs,
    start_date: '2017-01-01',
    end_date: nil
  )
  Rails.logger.debug "Updated Patrick Mahomes team association"
end

nfl_rodgers = Player.find_by(name: 'Aaron Rodgers', sport: nfl)
nfl_jets = Team.find_by(name: 'New York Jets', sport: nfl)
if nfl_rodgers && nfl_jets
  PlayerTeam.where(player: nfl_rodgers).destroy_all
  PlayerTeam.create!(
    player: nfl_rodgers,
    team: nfl_jets,
    start_date: '2023-01-01',
    end_date: nil
  )
  Rails.logger.debug "Updated Aaron Rodgers team association"
end

# NFL選手の年次記録
if nfl_player && nfl_team
  YearlyRecord.find_or_create_by!(player: nfl_player, team: nfl_team, sport: nfl, year: 2023) do |yr|
    yr.games_played = 17
    yr.stats = {
      'passing_yards' => 4200,
      'passing_attempts' => 600,
      'passing_completions' => 380,
      'passing_touchdowns' => 25,
      'interceptions' => 9,
      'rushing_yards' => 50,
      'rushing_attempts' => 20,
      'rushing_touchdowns' => 1,
    }
    yr.notes = 'Final season with Tampa Bay Buccaneers'
  end
  Rails.logger.debug "Added Tom Brady record"
end

# NFL選手の年次記録（Patrick Mahomes）
if nfl_mahomes && nfl_chiefs
  YearlyRecord.find_or_create_by!(player: nfl_mahomes, team: nfl_chiefs, sport: nfl, year: 2023) do |yr|
    yr.games_played = 16
    yr.stats = {
      'passing_yards' => 4800,
      'passing_attempts' => 650,
      'passing_completions' => 420,
      'passing_touchdowns' => 35,
      'interceptions' => 12,
      'rushing_yards' => 150,
      'rushing_attempts' => 50,
      'rushing_touchdowns' => 2,
    }
    yr.notes = 'Super Bowl MVP season'
  end
  Rails.logger.debug "Added Patrick Mahomes record"
end

# NFL選手の年次記録（Aaron Rodgers）
if nfl_rodgers && nfl_jets
  YearlyRecord.find_or_create_by!(player: nfl_rodgers, team: nfl_jets, sport: nfl, year: 2023) do |yr|
    yr.games_played = 1
    yr.stats = {
      'passing_yards' => 0,
      'passing_attempts' => 0,
      'passing_completions' => 0,
      'passing_touchdowns' => 0,
      'interceptions' => 0,
      'rushing_yards' => 0,
      'rushing_attempts' => 0,
      'rushing_touchdowns' => 0,
    }
    yr.notes = 'Injured in first game of the season'
  end
  Rails.logger.debug "Added Aaron Rodgers record"
end

Rails.logger.debug "NFL yearly records added successfully!"
Rails.logger.debug { "Total NFL yearly records: #{YearlyRecord.joins(:sport).where(sports: { code: 'NFL' }).count}" }
