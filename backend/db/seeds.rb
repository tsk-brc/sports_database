# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# frozen_string_literal: true

# スポーツデータの作成
puts "Creating sports..."

sports_data = [
  { name: 'Major League Baseball', code: 'MLB', description: 'Professional baseball league in North America' },
  { name: 'National Basketball Association', code: 'NBA', description: 'Professional basketball league in North America' },
  { name: 'National Football League', code: 'NFL', description: 'Professional football league in North America' },
  { name: 'Nippon Professional Baseball', code: 'NPB', description: 'Professional baseball league in Japan' }
]

sports_data.each do |sport_data|
  Sport.find_or_create_by!(code: sport_data[:code]) do |sport|
    sport.name = sport_data[:name]
    sport.description = sport_data[:description]
  end
end

mlb = Sport.find_by(code: 'MLB')
nba = Sport.find_by(code: 'NBA')
nfl = Sport.find_by(code: 'NFL')
npb = Sport.find_by(code: 'NPB')

puts "Created sports: #{Sport.pluck(:name).join(', ')}"

# サンプルチームデータ（MLB）
puts "Creating MLB teams..."

mlb_teams = [
  # American League - East
  { name: 'New York Yankees', league: 'MLB', conference: 'American League', division: 'East' },
  { name: 'Boston Red Sox', league: 'MLB', conference: 'American League', division: 'East' },
  { name: 'Toronto Blue Jays', league: 'MLB', conference: 'American League', division: 'East' },
  { name: 'Tampa Bay Rays', league: 'MLB', conference: 'American League', division: 'East' },
  { name: 'Baltimore Orioles', league: 'MLB', conference: 'American League', division: 'East' },
  
  # American League - Central
  { name: 'Cleveland Guardians', league: 'MLB', conference: 'American League', division: 'Central' },
  { name: 'Minnesota Twins', league: 'MLB', conference: 'American League', division: 'Central' },
  { name: 'Chicago White Sox', league: 'MLB', conference: 'American League', division: 'Central' },
  { name: 'Detroit Tigers', league: 'MLB', conference: 'American League', division: 'Central' },
  { name: 'Kansas City Royals', league: 'MLB', conference: 'American League', division: 'Central' },
  
  # American League - West
  { name: 'Houston Astros', league: 'MLB', conference: 'American League', division: 'West' },
  { name: 'Texas Rangers', league: 'MLB', conference: 'American League', division: 'West' },
  { name: 'Seattle Mariners', league: 'MLB', conference: 'American League', division: 'West' },
  { name: 'Los Angeles Angels', league: 'MLB', conference: 'American League', division: 'West' },
  { name: 'Oakland Athletics', league: 'MLB', conference: 'American League', division: 'West' },
  
  # National League - East
  { name: 'Atlanta Braves', league: 'MLB', conference: 'National League', division: 'East' },
  { name: 'New York Mets', league: 'MLB', conference: 'National League', division: 'East' },
  { name: 'Philadelphia Phillies', league: 'MLB', conference: 'National League', division: 'East' },
  { name: 'Washington Nationals', league: 'MLB', conference: 'National League', division: 'East' },
  { name: 'Miami Marlins', league: 'MLB', conference: 'National League', division: 'East' },
  
  # National League - Central
  { name: 'Milwaukee Brewers', league: 'MLB', conference: 'National League', division: 'Central' },
  { name: 'Chicago Cubs', league: 'MLB', conference: 'National League', division: 'Central' },
  { name: 'Cincinnati Reds', league: 'MLB', conference: 'National League', division: 'Central' },
  { name: 'Pittsburgh Pirates', league: 'MLB', conference: 'National League', division: 'Central' },
  { name: 'St. Louis Cardinals', league: 'MLB', conference: 'National League', division: 'Central' },
  
  # National League - West
  { name: 'Los Angeles Dodgers', league: 'MLB', conference: 'National League', division: 'West' },
  { name: 'San Francisco Giants', league: 'MLB', conference: 'National League', division: 'West' },
  { name: 'San Diego Padres', league: 'MLB', conference: 'National League', division: 'West' },
  { name: 'Arizona Diamondbacks', league: 'MLB', conference: 'National League', division: 'West' },
  { name: 'Colorado Rockies', league: 'MLB', conference: 'National League', division: 'West' }
]

mlb_teams.each do |team_data|
  Team.find_or_create_by!(name: team_data[:name], sport: mlb) do |team|
    team.league = team_data[:league]
    team.conference = team_data[:conference]
    team.division = team_data[:division]
    team.founded_year = team_data[:founded_year] if team_data[:founded_year]
  end
end

# サンプルチームデータ（NPB）
puts "Creating NPB teams..."

npb_teams = [
  # Central League
  { name: 'Yomiuri Giants', league: 'NPB', conference: 'Central League', division: 'Central' },
  { name: 'Hanshin Tigers', league: 'NPB', conference: 'Central League', division: 'Central' },
  { name: 'Chunichi Dragons', league: 'NPB', conference: 'Central League', division: 'Central' },
  { name: 'Hiroshima Toyo Carp', league: 'NPB', conference: 'Central League', division: 'Central' },
  { name: 'Yokohama DeNA BayStars', league: 'NPB', conference: 'Central League', division: 'Central' },
  { name: 'Tokyo Yakult Swallows', league: 'NPB', conference: 'Central League', division: 'Central' },
  
  # Pacific League
  { name: 'Fukuoka SoftBank Hawks', league: 'NPB', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Saitama Seibu Lions', league: 'NPB', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Hokkaido Nippon-Ham Fighters', league: 'NPB', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Tohoku Rakuten Golden Eagles', league: 'NPB', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Chiba Lotte Marines', league: 'NPB', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Orix Buffaloes', league: 'NPB', conference: 'Pacific League', division: 'Pacific' }
]

npb_teams.each do |team_data|
  Team.find_or_create_by!(name: team_data[:name], sport: npb) do |team|
    team.league = team_data[:league]
    team.conference = team_data[:conference]
    team.division = team_data[:division]
    team.founded_year = team_data[:founded_year] if team_data[:founded_year]
  end
end

# サンプルチームデータ（NBA）
puts "Creating NBA teams..."

nba_teams = [
  # Eastern Conference - Atlantic
  { name: 'Boston Celtics', league: 'NBA', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Philadelphia 76ers', league: 'NBA', conference: 'Eastern', division: 'Atlantic' },
  { name: 'New York Knicks', league: 'NBA', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Brooklyn Nets', league: 'NBA', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Toronto Raptors', league: 'NBA', conference: 'Eastern', division: 'Atlantic' },
  
  # Eastern Conference - Central
  { name: 'Milwaukee Bucks', league: 'NBA', conference: 'Eastern', division: 'Central' },
  { name: 'Cleveland Cavaliers', league: 'NBA', conference: 'Eastern', division: 'Central' },
  { name: 'Chicago Bulls', league: 'NBA', conference: 'Eastern', division: 'Central' },
  { name: 'Indiana Pacers', league: 'NBA', conference: 'Eastern', division: 'Central' },
  { name: 'Detroit Pistons', league: 'NBA', conference: 'Eastern', division: 'Central' },
  
  # Eastern Conference - Southeast
  { name: 'Miami Heat', league: 'NBA', conference: 'Eastern', division: 'Southeast' },
  { name: 'Atlanta Hawks', league: 'NBA', conference: 'Eastern', division: 'Southeast' },
  { name: 'Orlando Magic', league: 'NBA', conference: 'Eastern', division: 'Southeast' },
  { name: 'Charlotte Hornets', league: 'NBA', conference: 'Eastern', division: 'Southeast' },
  { name: 'Washington Wizards', league: 'NBA', conference: 'Eastern', division: 'Southeast' },
  
  # Western Conference - Northwest
  { name: 'Denver Nuggets', league: 'NBA', conference: 'Western', division: 'Northwest' },
  { name: 'Minnesota Timberwolves', league: 'NBA', conference: 'Western', division: 'Northwest' },
  { name: 'Oklahoma City Thunder', league: 'NBA', conference: 'Western', division: 'Northwest' },
  { name: 'Portland Trail Blazers', league: 'NBA', conference: 'Western', division: 'Northwest' },
  { name: 'Utah Jazz', league: 'NBA', conference: 'Western', division: 'Northwest' },
  
  # Western Conference - Pacific
  { name: 'Los Angeles Lakers', league: 'NBA', conference: 'Western', division: 'Pacific' },
  { name: 'Golden State Warriors', league: 'NBA', conference: 'Western', division: 'Pacific' },
  { name: 'Phoenix Suns', league: 'NBA', conference: 'Western', division: 'Pacific' },
  { name: 'Los Angeles Clippers', league: 'NBA', conference: 'Western', division: 'Pacific' },
  { name: 'Sacramento Kings', league: 'NBA', conference: 'Western', division: 'Pacific' },
  
  # Western Conference - Southwest
  { name: 'Dallas Mavericks', league: 'NBA', conference: 'Western', division: 'Southwest' },
  { name: 'Memphis Grizzlies', league: 'NBA', conference: 'Western', division: 'Southwest' },
  { name: 'New Orleans Pelicans', league: 'NBA', conference: 'Western', division: 'Southwest' },
  { name: 'Houston Rockets', league: 'NBA', conference: 'Western', division: 'Southwest' },
  { name: 'San Antonio Spurs', league: 'NBA', conference: 'Western', division: 'Southwest' }
]

nba_teams.each do |team_data|
  Team.find_or_create_by!(name: team_data[:name], sport: nba) do |team|
    team.league = team_data[:league]
    team.conference = team_data[:conference]
    team.division = team_data[:division]
    team.founded_year = team_data[:founded_year] if team_data[:founded_year]
  end
end

# サンプルチームデータ（NFL）
puts "Creating NFL teams..."

nfl_teams = [
  # AFC East
  { name: 'New England Patriots', league: 'NFL', conference: 'AFC', division: 'East' },
  { name: 'Buffalo Bills', league: 'NFL', conference: 'AFC', division: 'East' },
  { name: 'Miami Dolphins', league: 'NFL', conference: 'AFC', division: 'East' },
  { name: 'New York Jets', league: 'NFL', conference: 'AFC', division: 'East' },
  
  # AFC North
  { name: 'Pittsburgh Steelers', league: 'NFL', conference: 'AFC', division: 'North' },
  { name: 'Baltimore Ravens', league: 'NFL', conference: 'AFC', division: 'North' },
  { name: 'Cleveland Browns', league: 'NFL', conference: 'AFC', division: 'North' },
  { name: 'Cincinnati Bengals', league: 'NFL', conference: 'AFC', division: 'North' },
  
  # AFC South
  { name: 'Tennessee Titans', league: 'NFL', conference: 'AFC', division: 'South' },
  { name: 'Indianapolis Colts', league: 'NFL', conference: 'AFC', division: 'South' },
  { name: 'Jacksonville Jaguars', league: 'NFL', conference: 'AFC', division: 'South' },
  { name: 'Houston Texans', league: 'NFL', conference: 'AFC', division: 'South' },
  
  # AFC West
  { name: 'Kansas City Chiefs', league: 'NFL', conference: 'AFC', division: 'West' },
  { name: 'Las Vegas Raiders', league: 'NFL', conference: 'AFC', division: 'West' },
  { name: 'Los Angeles Chargers', league: 'NFL', conference: 'AFC', division: 'West' },
  { name: 'Denver Broncos', league: 'NFL', conference: 'AFC', division: 'West' },
  
  # NFC East
  { name: 'Dallas Cowboys', league: 'NFL', conference: 'NFC', division: 'East' },
  { name: 'Philadelphia Eagles', league: 'NFL', conference: 'NFC', division: 'East' },
  { name: 'New York Giants', league: 'NFL', conference: 'NFC', division: 'East' },
  { name: 'Washington Commanders', league: 'NFL', conference: 'NFC', division: 'East' },
  
  # NFC North
  { name: 'Green Bay Packers', league: 'NFL', conference: 'NFC', division: 'North' },
  { name: 'Detroit Lions', league: 'NFL', conference: 'NFC', division: 'North' },
  { name: 'Minnesota Vikings', league: 'NFL', conference: 'NFC', division: 'North' },
  { name: 'Chicago Bears', league: 'NFL', conference: 'NFC', division: 'North' },
  
  # NFC South
  { name: 'Tampa Bay Buccaneers', league: 'NFL', conference: 'NFC', division: 'South' },
  { name: 'New Orleans Saints', league: 'NFL', conference: 'NFC', division: 'South' },
  { name: 'Atlanta Falcons', league: 'NFL', conference: 'NFC', division: 'South' },
  { name: 'Carolina Panthers', league: 'NFL', conference: 'NFC', division: 'South' },
  
  # NFC West
  { name: 'San Francisco 49ers', league: 'NFL', conference: 'NFC', division: 'West' },
  { name: 'Los Angeles Rams', league: 'NFL', conference: 'NFC', division: 'West' },
  { name: 'Seattle Seahawks', league: 'NFL', conference: 'NFC', division: 'West' },
  { name: 'Arizona Cardinals', league: 'NFL', conference: 'NFC', division: 'West' }
]

nfl_teams.each do |team_data|
  Team.find_or_create_by!(name: team_data[:name], sport: nfl) do |team|
    team.league = team_data[:league]
    team.conference = team_data[:conference]
    team.division = team_data[:division]
    team.founded_year = team_data[:founded_year] if team_data[:founded_year]
  end
end

puts "Created teams for all sports"

# サンプル選手データ（MLB）
puts "Creating sample MLB players..."

mlb_players = [
  { name: 'Mike Trout', position: 'CF', birth_date: '1991-08-07', height: 188, weight: 107 },
  { name: 'Shohei Ohtani', position: 'P/DH', birth_date: '1994-07-05', height: 193, weight: 95, player_identifier: 'ohtani_shohei_19940705' },
  { name: 'Aaron Judge', position: 'RF', birth_date: '1992-04-26', height: 201, weight: 127 },
  { name: 'Yoshinobu Yamamoto', position: 'P', birth_date: '1998-08-17', height: 178, weight: 80, player_identifier: 'yamamoto_yoshinobu_19980817' }
]

mlb_players.each do |player_data|
  Player.create!(player_data.merge(sport: mlb))
end

# サンプル選手データ（NPB）
puts "Creating sample NPB players..."

npb_players = [
  { name: 'Yoshinobu Yamamoto', position: 'P', birth_date: '1998-08-17', height: 178, weight: 80, player_identifier: 'yamamoto_yoshinobu_19980817' },
  { name: 'Shohei Ohtani', position: 'P/DH', birth_date: '1994-07-05', height: 193, weight: 95, player_identifier: 'ohtani_shohei_19940705' },
  { name: 'Munetaka Murakami', position: '3B', birth_date: '2000-02-02', height: 183, weight: 95 },
  { name: 'Roki Sasaki', position: 'P', birth_date: '2001-11-03', height: 189, weight: 85 }
]

npb_players.each do |player_data|
  Player.create!(player_data.merge(sport: npb))
end

# サンプル選手データ（NBA）
puts "Creating sample NBA players..."

nba_players = [
  { name: 'LeBron James', position: 'SF', birth_date: '1984-12-30', height: 206, weight: 113 },
  { name: 'Stephen Curry', position: 'PG', birth_date: '1988-03-14', height: 188, weight: 84 },
  { name: 'Kevin Durant', position: 'SF', birth_date: '1988-09-29', height: 208, weight: 109 }
]

nba_players.each do |player_data|
  Player.find_or_create_by!(name: player_data[:name], birth_date: player_data[:birth_date], sport: nba) do |player|
    player.position = player_data[:position]
    player.height = player_data[:height]
    player.weight = player_data[:weight]
  end
end

# サンプル選手データ（NFL）
puts "Creating sample NFL players..."

nfl_players = [
  { name: 'Tom Brady', position: 'QB', birth_date: '1977-08-03', height: 193, weight: 102 },
  { name: 'Patrick Mahomes', position: 'QB', birth_date: '1995-09-17', height: 188, weight: 102 },
  { name: 'Aaron Rodgers', position: 'QB', birth_date: '1983-12-02', height: 188, weight: 102 }
]

nfl_players.each do |player_data|
  Player.find_or_create_by!(name: player_data[:name], birth_date: player_data[:birth_date], sport: nfl) do |player|
    player.position = player_data[:position]
    player.height = player_data[:height]
    player.weight = player_data[:weight]
  end
end

puts "Created players for all sports"

# サンプルPlayerTeamデータの作成
puts "Creating sample PlayerTeam associations..."

# MLB選手のチーム所属
mlb_player = Player.find_by(name: 'Mike Trout')
mlb_team = Team.find_by(name: 'Los Angeles Angels')
if mlb_player && mlb_team
  PlayerTeam.find_or_create_by!(player: mlb_player, team: mlb_team, start_date: '2011-07-08') do |pt|
    pt.end_date = nil
  end
end

# NPB選手のチーム所属
npb_player = Player.find_by(name: 'Yoshinobu Yamamoto', sport: npb)
npb_team = Team.find_by(name: 'Orix Buffaloes')
if npb_player && npb_team
  PlayerTeam.find_or_create_by!(player: npb_player, team: npb_team, start_date: '2017-04-01') do |pt|
    pt.end_date = '2023-12-31'
  end
end

# MLB選手のチーム所属（山本由伸）
mlb_yamamoto = Player.find_by(name: 'Yoshinobu Yamamoto', sport: mlb)
mlb_team_dodgers = Team.find_by(name: 'Los Angeles Dodgers')
if mlb_yamamoto && mlb_team_dodgers
  PlayerTeam.create!(
    player: mlb_yamamoto,
    team: mlb_team_dodgers,
    start_date: '2024-01-01',
    end_date: nil
  )
end

# NPB選手のチーム所属（大谷翔平）
npb_ohtani = Player.find_by(name: 'Shohei Ohtani', sport: npb)
npb_team_fighters = Team.find_by(name: 'Hokkaido Nippon-Ham Fighters')
if npb_ohtani && npb_team_fighters
  PlayerTeam.create!(
    player: npb_ohtani,
    team: npb_team_fighters,
    start_date: '2013-04-01',
    end_date: '2017-12-31'
  )
end

# MLB選手のチーム所属（大谷翔平）
mlb_ohtani = Player.find_by(name: 'Shohei Ohtani', sport: mlb)
mlb_team_angels = Team.find_by(name: 'Los Angeles Angels')
if mlb_ohtani && mlb_team_angels
  PlayerTeam.create!(
    player: mlb_ohtani,
    team: mlb_team_angels,
    start_date: '2018-01-01',
    end_date: '2023-12-31'
  )
end

# NBA選手のチーム所属
nba_player = Player.find_by(name: 'LeBron James')
nba_team = Team.find_by(name: 'Los Angeles Lakers')
if nba_player && nba_team
  PlayerTeam.find_or_create_by!(player: nba_player, team: nba_team, start_date: '2018-07-01') do |pt|
    pt.end_date = nil
  end
end

# NFL選手のチーム所属
nfl_player = Player.find_by(name: 'Tom Brady')
nfl_team = Team.find_by(name: 'Tampa Bay Buccaneers')
if nfl_player && nfl_team
  PlayerTeam.find_or_create_by!(player: nfl_player, team: nfl_team, start_date: '2020-03-20') do |pt|
    pt.end_date = '2022-12-31'
  end
end

puts "Created PlayerTeam associations"

# サンプルDailyRecordデータの作成
puts "Creating sample DailyRecord data..."

# MLB選手の日次記録
if mlb_player && mlb_team
  DailyRecord.find_or_create_by!(player: mlb_player, team: mlb_team, sport: mlb, game_date: '2023-06-15') do |dr|
    dr.stats = {
      'at_bats' => 4,
      'hits' => 2,
      'runs' => 1,
      'rbis' => 2,
      'home_runs' => 1,
      'stolen_bases' => 0,
      'walks' => 1,
      'strikeouts' => 0
    }
    dr.notes = 'Great performance with a home run'
  end
end

# NPB選手の日次記録
if npb_player && npb_team
  DailyRecord.find_or_create_by!(player: npb_player, team: npb_team, sport: npb, game_date: '2023-08-20') do |dr|
    dr.stats = {
      'innings_pitched' => 9,
      'hits_allowed' => 3,
      'runs_allowed' => 0,
      'earned_runs' => 0,
      'walks' => 1,
      'strikeouts' => 14,
      'wins' => 1,
      'losses' => 0
    }
    dr.notes = 'Complete game shutout with 14 strikeouts'
  end
end

# MLB選手の日次記録（山本由伸）
if mlb_yamamoto && mlb_team_dodgers
  DailyRecord.find_or_create_by!(player: mlb_yamamoto, team: mlb_team_dodgers, sport: mlb, game_date: '2024-04-15') do |dr|
    dr.stats = {
      'innings_pitched' => 6,
      'hits_allowed' => 5,
      'runs_allowed' => 2,
      'earned_runs' => 2,
      'walks' => 2,
      'strikeouts' => 8,
      'wins' => 1,
      'losses' => 0
    }
    dr.notes = 'MLB debut game - solid performance'
  end
end

puts "Created DailyRecord data"

# サンプルYearlyRecordデータの作成
puts "Creating sample YearlyRecord data..."

# MLB選手の年次記録
if mlb_player && mlb_team
  YearlyRecord.find_or_create_by!(player: mlb_player, team: mlb_team, sport: mlb, year: 2023) do |yr|
    yr.games_played = 82
    yr.stats = {
      'at_bats' => 308,
      'hits' => 85,
      'runs' => 54,
      'rbis' => 41,
      'home_runs' => 18,
      'stolen_bases' => 2,
      'walks' => 55,
      'strikeouts' => 85
    }
    yr.notes = 'Solid season despite injury'
  end
end

# NPB選手の年次記録
if npb_player && npb_team
  YearlyRecord.find_or_create_by!(player: npb_player, team: npb_team, sport: npb, year: 2023) do |yr|
    yr.games_played = 23
    yr.stats = {
      'innings_pitched' => 164,
      'hits_allowed' => 128,
      'runs_allowed' => 28,
      'earned_runs' => 25,
      'walks' => 28,
      'strikeouts' => 169,
      'wins' => 16,
      'losses' => 6,
      'era' => 1.21,
      'whip' => 0.88
    }
    yr.notes = 'Outstanding season with low ERA'
  end
end

# MLB選手の年次記録（山本由伸）
if mlb_yamamoto && mlb_team_dodgers
  YearlyRecord.create!(
    player: mlb_yamamoto,
    team: mlb_team_dodgers,
    sport: mlb,
    year: 2024,
    games_played: 15,
    stats: {
      'innings_pitched' => 85,
      'hits_allowed' => 75,
      'runs_allowed' => 35,
      'earned_runs' => 32,
      'walks' => 25,
      'strikeouts' => 95,
      'wins' => 8,
      'losses' => 4,
      'era' => 3.39,
      'whip' => 1.18
    },
    notes: 'First MLB season - adapting to new league'
  )
end

# NPB選手の年次記録（大谷翔平）
if npb_ohtani && npb_team_fighters
  YearlyRecord.create!(
    player: npb_ohtani,
    team: npb_team_fighters,
    sport: npb,
    year: 2016,
    games_played: 140,
    stats: {
      # 投球成績
      'innings_pitched' => 140,
      'hits_allowed' => 118,
      'runs_allowed' => 45,
      'earned_runs' => 42,
      'walks' => 55,
      'strikeouts' => 174,
      'wins' => 10,
      'losses' => 4,
      'era' => 2.12,
      'whip' => 1.24,
      # 打撃成績
      'at_bats' => 382,
      'hits' => 104,
      'runs' => 65,
      'rbis' => 44,
      'home_runs' => 22,
      'stolen_bases' => 7,
      'walks' => 54,
      'strikeouts' => 98
    },
    notes: 'Outstanding dual-threat season in NPB'
  )
end

# MLB選手の年次記録（大谷翔平）
if mlb_ohtani && mlb_team_angels
  YearlyRecord.create!(
    player: mlb_ohtani,
    team: mlb_team_angels,
    sport: mlb,
    year: 2023,
    games_played: 135,
    stats: {
      # 投球成績
      'innings_pitched' => 132,
      'hits_allowed' => 85,
      'runs_allowed' => 55,
      'earned_runs' => 51,
      'walks' => 55,
      'strikeouts' => 167,
      'wins' => 10,
      'losses' => 5,
      'era' => 3.14,
      'whip' => 1.06,
      # 打撃成績
      'at_bats' => 497,
      'hits' => 151,
      'runs' => 95,
      'rbis' => 95,
      'home_runs' => 44,
      'stolen_bases' => 20,
      'walks' => 91,
      'strikeouts' => 184
    },
    notes: 'MVP season with outstanding dual performance'
  )
end

# NFL選手の年次記録
nfl_player = Player.find_by(name: 'Tom Brady')
nfl_team = Team.find_by(name: 'Tampa Bay Buccaneers')
if nfl_player && nfl_team
  YearlyRecord.create!(
    player: nfl_player,
    team: nfl_team,
    sport: nfl,
    year: 2023,
    games_played: 17,
    stats: {
      'passing_yards' => 4200,
      'passing_touchdowns' => 25,
      'passing_interceptions' => 9,
      'rushing_yards' => 50,
      'rushing_touchdowns' => 1,
      'fumbles' => 3,
      'fumbles_lost' => 1
    },
    notes: 'Final season with Tampa Bay Buccaneers'
  )
end

# NFL選手の年次記録（Patrick Mahomes）
nfl_mahomes = Player.find_by(name: 'Patrick Mahomes')
nfl_chiefs = Team.find_by(name: 'Kansas City Chiefs')
if nfl_mahomes && nfl_chiefs
  YearlyRecord.create!(
    player: nfl_mahomes,
    team: nfl_chiefs,
    sport: nfl,
    year: 2023,
    games_played: 16,
    stats: {
      'passing_yards' => 4800,
      'passing_touchdowns' => 35,
      'passing_interceptions' => 12,
      'rushing_yards' => 150,
      'rushing_touchdowns' => 2,
      'fumbles' => 2,
      'fumbles_lost' => 1
    },
    notes: 'Super Bowl MVP season'
  )
end

# NFL選手の年次記録（Aaron Rodgers）
nfl_rodgers = Player.find_by(name: 'Aaron Rodgers')
nfl_jets = Team.find_by(name: 'New York Jets')
if nfl_rodgers && nfl_jets
  YearlyRecord.create!(
    player: nfl_rodgers,
    team: nfl_jets,
    sport: nfl,
    year: 2023,
    games_played: 1,
    stats: {
      'passing_yards' => 0,
      'passing_touchdowns' => 0,
      'passing_interceptions' => 0,
      'rushing_yards' => 0,
      'rushing_touchdowns' => 0,
      'fumbles' => 0,
      'fumbles_lost' => 0
    },
    notes: 'Injured in first game of the season'
  )
end

puts "Created YearlyRecord data"

puts "Database seeding completed successfully!"
