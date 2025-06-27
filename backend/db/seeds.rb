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
  Sport.create!(sport_data)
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
  { name: 'New York Yankees', league: 'American League', city: 'New York', conference: 'American League', division: 'East' },
  { name: 'Boston Red Sox', league: 'American League', city: 'Boston', conference: 'American League', division: 'East' },
  { name: 'Toronto Blue Jays', league: 'American League', city: 'Toronto', conference: 'American League', division: 'East' },
  { name: 'Tampa Bay Rays', league: 'American League', city: 'Tampa Bay', conference: 'American League', division: 'East' },
  { name: 'Baltimore Orioles', league: 'American League', city: 'Baltimore', conference: 'American League', division: 'East' },
  
  # American League - Central
  { name: 'Cleveland Guardians', league: 'American League', city: 'Cleveland', conference: 'American League', division: 'Central' },
  { name: 'Minnesota Twins', league: 'American League', city: 'Minneapolis', conference: 'American League', division: 'Central' },
  { name: 'Chicago White Sox', league: 'American League', city: 'Chicago', conference: 'American League', division: 'Central' },
  { name: 'Detroit Tigers', league: 'American League', city: 'Detroit', conference: 'American League', division: 'Central' },
  { name: 'Kansas City Royals', league: 'American League', city: 'Kansas City', conference: 'American League', division: 'Central' },
  
  # American League - West
  { name: 'Houston Astros', league: 'American League', city: 'Houston', conference: 'American League', division: 'West' },
  { name: 'Texas Rangers', league: 'American League', city: 'Arlington', conference: 'American League', division: 'West' },
  { name: 'Seattle Mariners', league: 'American League', city: 'Seattle', conference: 'American League', division: 'West' },
  { name: 'Los Angeles Angels', league: 'American League', city: 'Anaheim', conference: 'American League', division: 'West' },
  { name: 'Oakland Athletics', league: 'American League', city: 'Oakland', conference: 'American League', division: 'West' },
  
  # National League - East
  { name: 'Atlanta Braves', league: 'National League', city: 'Atlanta', conference: 'National League', division: 'East' },
  { name: 'New York Mets', league: 'National League', city: 'New York', conference: 'National League', division: 'East' },
  { name: 'Philadelphia Phillies', league: 'National League', city: 'Philadelphia', conference: 'National League', division: 'East' },
  { name: 'Washington Nationals', league: 'National League', city: 'Washington', conference: 'National League', division: 'East' },
  { name: 'Miami Marlins', league: 'National League', city: 'Miami', conference: 'National League', division: 'East' },
  
  # National League - Central
  { name: 'Milwaukee Brewers', league: 'National League', city: 'Milwaukee', conference: 'National League', division: 'Central' },
  { name: 'Chicago Cubs', league: 'National League', city: 'Chicago', conference: 'National League', division: 'Central' },
  { name: 'Cincinnati Reds', league: 'National League', city: 'Cincinnati', conference: 'National League', division: 'Central' },
  { name: 'Pittsburgh Pirates', league: 'National League', city: 'Pittsburgh', conference: 'National League', division: 'Central' },
  { name: 'St. Louis Cardinals', league: 'National League', city: 'St. Louis', conference: 'National League', division: 'Central' },
  
  # National League - West
  { name: 'Los Angeles Dodgers', league: 'National League', city: 'Los Angeles', conference: 'National League', division: 'West' },
  { name: 'San Francisco Giants', league: 'National League', city: 'San Francisco', conference: 'National League', division: 'West' },
  { name: 'San Diego Padres', league: 'National League', city: 'San Diego', conference: 'National League', division: 'West' },
  { name: 'Arizona Diamondbacks', league: 'National League', city: 'Phoenix', conference: 'National League', division: 'West' },
  { name: 'Colorado Rockies', league: 'National League', city: 'Denver', conference: 'National League', division: 'West' }
]

mlb_teams.each do |team_data|
  Team.create!(team_data.merge(sport: mlb))
end

# サンプルチームデータ（NPB）
puts "Creating NPB teams..."

npb_teams = [
  # Central League
  { name: 'Yomiuri Giants', league: 'Central League', city: 'Tokyo', conference: 'Central League', division: 'Central' },
  { name: 'Hanshin Tigers', league: 'Central League', city: 'Osaka', conference: 'Central League', division: 'Central' },
  { name: 'Chunichi Dragons', league: 'Central League', city: 'Nagoya', conference: 'Central League', division: 'Central' },
  { name: 'Hiroshima Toyo Carp', league: 'Central League', city: 'Hiroshima', conference: 'Central League', division: 'Central' },
  { name: 'Yokohama DeNA BayStars', league: 'Central League', city: 'Yokohama', conference: 'Central League', division: 'Central' },
  { name: 'Tokyo Yakult Swallows', league: 'Central League', city: 'Tokyo', conference: 'Central League', division: 'Central' },
  
  # Pacific League
  { name: 'Fukuoka SoftBank Hawks', league: 'Pacific League', city: 'Fukuoka', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Saitama Seibu Lions', league: 'Pacific League', city: 'Saitama', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Hokkaido Nippon-Ham Fighters', league: 'Pacific League', city: 'Sapporo', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Tohoku Rakuten Golden Eagles', league: 'Pacific League', city: 'Sendai', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Chiba Lotte Marines', league: 'Pacific League', city: 'Chiba', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Orix Buffaloes', league: 'Pacific League', city: 'Osaka', conference: 'Pacific League', division: 'Pacific' }
]

npb_teams.each do |team_data|
  Team.create!(team_data.merge(sport: npb))
end

# サンプルチームデータ（NBA）
puts "Creating NBA teams..."

nba_teams = [
  # Eastern Conference - Atlantic
  { name: 'Boston Celtics', league: 'NBA', city: 'Boston', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Philadelphia 76ers', league: 'NBA', city: 'Philadelphia', conference: 'Eastern', division: 'Atlantic' },
  { name: 'New York Knicks', league: 'NBA', city: 'New York', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Brooklyn Nets', league: 'NBA', city: 'Brooklyn', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Toronto Raptors', league: 'NBA', city: 'Toronto', conference: 'Eastern', division: 'Atlantic' },
  
  # Eastern Conference - Central
  { name: 'Milwaukee Bucks', league: 'NBA', city: 'Milwaukee', conference: 'Eastern', division: 'Central' },
  { name: 'Cleveland Cavaliers', league: 'NBA', city: 'Cleveland', conference: 'Eastern', division: 'Central' },
  { name: 'Chicago Bulls', league: 'NBA', city: 'Chicago', conference: 'Eastern', division: 'Central' },
  { name: 'Indiana Pacers', league: 'NBA', city: 'Indianapolis', conference: 'Eastern', division: 'Central' },
  { name: 'Detroit Pistons', league: 'NBA', city: 'Detroit', conference: 'Eastern', division: 'Central' },
  
  # Eastern Conference - Southeast
  { name: 'Miami Heat', league: 'NBA', city: 'Miami', conference: 'Eastern', division: 'Southeast' },
  { name: 'Atlanta Hawks', league: 'NBA', city: 'Atlanta', conference: 'Eastern', division: 'Southeast' },
  { name: 'Orlando Magic', league: 'NBA', city: 'Orlando', conference: 'Eastern', division: 'Southeast' },
  { name: 'Charlotte Hornets', league: 'NBA', city: 'Charlotte', conference: 'Eastern', division: 'Southeast' },
  { name: 'Washington Wizards', league: 'NBA', city: 'Washington', conference: 'Eastern', division: 'Southeast' },
  
  # Western Conference - Northwest
  { name: 'Denver Nuggets', league: 'NBA', city: 'Denver', conference: 'Western', division: 'Northwest' },
  { name: 'Minnesota Timberwolves', league: 'NBA', city: 'Minneapolis', conference: 'Western', division: 'Northwest' },
  { name: 'Oklahoma City Thunder', league: 'NBA', city: 'Oklahoma City', conference: 'Western', division: 'Northwest' },
  { name: 'Portland Trail Blazers', league: 'NBA', city: 'Portland', conference: 'Western', division: 'Northwest' },
  { name: 'Utah Jazz', league: 'NBA', city: 'Salt Lake City', conference: 'Western', division: 'Northwest' },
  
  # Western Conference - Pacific
  { name: 'Los Angeles Lakers', league: 'NBA', city: 'Los Angeles', conference: 'Western', division: 'Pacific' },
  { name: 'Golden State Warriors', league: 'NBA', city: 'San Francisco', conference: 'Western', division: 'Pacific' },
  { name: 'Phoenix Suns', league: 'NBA', city: 'Phoenix', conference: 'Western', division: 'Pacific' },
  { name: 'Los Angeles Clippers', league: 'NBA', city: 'Los Angeles', conference: 'Western', division: 'Pacific' },
  { name: 'Sacramento Kings', league: 'NBA', city: 'Sacramento', conference: 'Western', division: 'Pacific' },
  
  # Western Conference - Southwest
  { name: 'Dallas Mavericks', league: 'NBA', city: 'Dallas', conference: 'Western', division: 'Southwest' },
  { name: 'Memphis Grizzlies', league: 'NBA', city: 'Memphis', conference: 'Western', division: 'Southwest' },
  { name: 'New Orleans Pelicans', league: 'NBA', city: 'New Orleans', conference: 'Western', division: 'Southwest' },
  { name: 'Houston Rockets', league: 'NBA', city: 'Houston', conference: 'Western', division: 'Southwest' },
  { name: 'San Antonio Spurs', league: 'NBA', city: 'San Antonio', conference: 'Western', division: 'Southwest' }
]

nba_teams.each do |team_data|
  Team.create!(team_data.merge(sport: nba))
end

# サンプルチームデータ（NFL）
puts "Creating NFL teams..."

nfl_teams = [
  # AFC East
  { name: 'New England Patriots', league: 'NFL', city: 'Foxborough', conference: 'AFC', division: 'East' },
  { name: 'Buffalo Bills', league: 'NFL', city: 'Buffalo', conference: 'AFC', division: 'East' },
  { name: 'Miami Dolphins', league: 'NFL', city: 'Miami', conference: 'AFC', division: 'East' },
  { name: 'New York Jets', league: 'NFL', city: 'East Rutherford', conference: 'AFC', division: 'East' },
  
  # AFC North
  { name: 'Pittsburgh Steelers', league: 'NFL', city: 'Pittsburgh', conference: 'AFC', division: 'North' },
  { name: 'Baltimore Ravens', league: 'NFL', city: 'Baltimore', conference: 'AFC', division: 'North' },
  { name: 'Cleveland Browns', league: 'NFL', city: 'Cleveland', conference: 'AFC', division: 'North' },
  { name: 'Cincinnati Bengals', league: 'NFL', city: 'Cincinnati', conference: 'AFC', division: 'North' },
  
  # AFC South
  { name: 'Tennessee Titans', league: 'NFL', city: 'Nashville', conference: 'AFC', division: 'South' },
  { name: 'Indianapolis Colts', league: 'NFL', city: 'Indianapolis', conference: 'AFC', division: 'South' },
  { name: 'Jacksonville Jaguars', league: 'NFL', city: 'Jacksonville', conference: 'AFC', division: 'South' },
  { name: 'Houston Texans', league: 'NFL', city: 'Houston', conference: 'AFC', division: 'South' },
  
  # AFC West
  { name: 'Kansas City Chiefs', league: 'NFL', city: 'Kansas City', conference: 'AFC', division: 'West' },
  { name: 'Las Vegas Raiders', league: 'NFL', city: 'Las Vegas', conference: 'AFC', division: 'West' },
  { name: 'Los Angeles Chargers', league: 'NFL', city: 'Los Angeles', conference: 'AFC', division: 'West' },
  { name: 'Denver Broncos', league: 'NFL', city: 'Denver', conference: 'AFC', division: 'West' },
  
  # NFC East
  { name: 'Dallas Cowboys', league: 'NFL', city: 'Arlington', conference: 'NFC', division: 'East' },
  { name: 'Philadelphia Eagles', league: 'NFL', city: 'Philadelphia', conference: 'NFC', division: 'East' },
  { name: 'New York Giants', league: 'NFL', city: 'East Rutherford', conference: 'NFC', division: 'East' },
  { name: 'Washington Commanders', league: 'NFL', city: 'Landover', conference: 'NFC', division: 'East' },
  
  # NFC North
  { name: 'Green Bay Packers', league: 'NFL', city: 'Green Bay', conference: 'NFC', division: 'North' },
  { name: 'Detroit Lions', league: 'NFL', city: 'Detroit', conference: 'NFC', division: 'North' },
  { name: 'Minnesota Vikings', league: 'NFL', city: 'Minneapolis', conference: 'NFC', division: 'North' },
  { name: 'Chicago Bears', league: 'NFL', city: 'Chicago', conference: 'NFC', division: 'North' },
  
  # NFC South
  { name: 'Tampa Bay Buccaneers', league: 'NFL', city: 'Tampa', conference: 'NFC', division: 'South' },
  { name: 'New Orleans Saints', league: 'NFL', city: 'New Orleans', conference: 'NFC', division: 'South' },
  { name: 'Atlanta Falcons', league: 'NFL', city: 'Atlanta', conference: 'NFC', division: 'South' },
  { name: 'Carolina Panthers', league: 'NFL', city: 'Charlotte', conference: 'NFC', division: 'South' },
  
  # NFC West
  { name: 'San Francisco 49ers', league: 'NFL', city: 'Santa Clara', conference: 'NFC', division: 'West' },
  { name: 'Los Angeles Rams', league: 'NFL', city: 'Los Angeles', conference: 'NFC', division: 'West' },
  { name: 'Seattle Seahawks', league: 'NFL', city: 'Seattle', conference: 'NFC', division: 'West' },
  { name: 'Arizona Cardinals', league: 'NFL', city: 'Glendale', conference: 'NFC', division: 'West' }
]

nfl_teams.each do |team_data|
  Team.create!(team_data.merge(sport: nfl))
end

puts "Created teams for all sports"

# サンプル選手データ（MLB）
puts "Creating sample MLB players..."

mlb_players = [
  { name: 'Mike Trout', position: 'CF', birth_date: '1991-08-07', height: 188, weight: 107 },
  { name: 'Shohei Ohtani', position: 'P/DH', birth_date: '1994-07-05', height: 193, weight: 95 },
  { name: 'Aaron Judge', position: 'RF', birth_date: '1992-04-26', height: 201, weight: 127 }
]

mlb_players.each do |player_data|
  Player.create!(player_data.merge(sport: mlb))
end

# サンプル選手データ（NPB）
puts "Creating sample NPB players..."

npb_players = [
  { name: 'Yoshinobu Yamamoto', position: 'P', birth_date: '1998-08-17', height: 178, weight: 80 },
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
  Player.create!(player_data.merge(sport: nba))
end

# サンプル選手データ（NFL）
puts "Creating sample NFL players..."

nfl_players = [
  { name: 'Tom Brady', position: 'QB', birth_date: '1977-08-03', height: 193, weight: 102 },
  { name: 'Patrick Mahomes', position: 'QB', birth_date: '1995-09-17', height: 188, weight: 102 },
  { name: 'Aaron Rodgers', position: 'QB', birth_date: '1983-12-02', height: 188, weight: 102 }
]

nfl_players.each do |player_data|
  Player.create!(player_data.merge(sport: nfl))
end

puts "Created players for all sports"

# サンプルPlayerTeamデータの作成
puts "Creating sample PlayerTeam associations..."

# MLB選手のチーム所属
mlb_player = Player.find_by(name: 'Mike Trout')
mlb_team = Team.find_by(name: 'Los Angeles Angels')
if mlb_player && mlb_team
  PlayerTeam.create!(
    player: mlb_player,
    team: mlb_team,
    start_date: '2011-07-08',
    end_date: nil
  )
end

# NPB選手のチーム所属
npb_player = Player.find_by(name: 'Yoshinobu Yamamoto')
npb_team = Team.find_by(name: 'Orix Buffaloes')
if npb_player && npb_team
  PlayerTeam.create!(
    player: npb_player,
    team: npb_team,
    start_date: '2017-04-01',
    end_date: '2023-12-31'
  )
end

# NBA選手のチーム所属
nba_player = Player.find_by(name: 'LeBron James')
nba_team = Team.find_by(name: 'Los Angeles Lakers')
if nba_player && nba_team
  PlayerTeam.create!(
    player: nba_player,
    team: nba_team,
    start_date: '2018-07-01',
    end_date: nil
  )
end

# NFL選手のチーム所属
nfl_player = Player.find_by(name: 'Tom Brady')
nfl_team = Team.find_by(name: 'Tampa Bay Buccaneers')
if nfl_player && nfl_team
  PlayerTeam.create!(
    player: nfl_player,
    team: nfl_team,
    start_date: '2020-03-20',
    end_date: '2022-12-31'
  )
end

puts "Created PlayerTeam associations"

# サンプルDailyRecordデータの作成
puts "Creating sample DailyRecord data..."

# MLB選手の日次記録
if mlb_player && mlb_team
  DailyRecord.create!(
    player: mlb_player,
    team: mlb_team,
    sport: mlb,
    game_date: '2023-06-15',
    stats: {
      'at_bats' => 4,
      'hits' => 2,
      'runs' => 1,
      'rbis' => 2,
      'home_runs' => 1,
      'stolen_bases' => 0,
      'walks' => 1,
      'strikeouts' => 0
    },
    notes: 'Great performance with a home run'
  )
end

# NPB選手の日次記録
if npb_player && npb_team
  DailyRecord.create!(
    player: npb_player,
    team: npb_team,
    sport: npb,
    game_date: '2023-08-20',
    stats: {
      'innings_pitched' => 9,
      'hits_allowed' => 3,
      'runs_allowed' => 0,
      'earned_runs' => 0,
      'walks' => 1,
      'strikeouts' => 14,
      'wins' => 1,
      'losses' => 0
    },
    notes: 'Complete game shutout with 14 strikeouts'
  )
end

puts "Created DailyRecord data"

# サンプルYearlyRecordデータの作成
puts "Creating sample YearlyRecord data..."

# MLB選手の年次記録
if mlb_player && mlb_team
  YearlyRecord.create!(
    player: mlb_player,
    team: mlb_team,
    sport: mlb,
    year: 2023,
    games_played: 82,
    stats: {
      'at_bats' => 308,
      'hits' => 85,
      'runs' => 54,
      'rbis' => 41,
      'home_runs' => 18,
      'stolen_bases' => 2,
      'walks' => 55,
      'strikeouts' => 85
    },
    notes: 'Solid season despite injury'
  )
end

# NPB選手の年次記録
if npb_player && npb_team
  YearlyRecord.create!(
    player: npb_player,
    team: npb_team,
    sport: npb,
    year: 2023,
    games_played: 23,
    stats: {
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
    },
    notes: 'Outstanding season with low ERA'
  )
end

puts "Created YearlyRecord data"

puts "Database seeding completed successfully!"
