# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# 競技データの作成
puts "Creating sports..."

mlb = Sport.create!(
  name: 'Major League Baseball',
  code: 'MLB',
  description: 'アメリカのプロ野球リーグ'
)

npb = Sport.create!(
  name: 'Nippon Professional Baseball',
  code: 'NPB',
  description: '日本のプロ野球リーグ'
)

nba = Sport.create!(
  name: 'National Basketball Association',
  code: 'NBA',
  description: 'アメリカのプロバスケットボールリーグ'
)

nfl = Sport.create!(
  name: 'National Football League',
  code: 'NFL',
  description: 'アメリカのプロフットボールリーグ'
)

puts "Created sports: #{Sport.pluck(:name).join(', ')}"

# サンプルチームデータ（MLB）
puts "Creating MLB teams..."

mlb_teams = [
  # American League East
  { name: 'New York Yankees', conference: 'American League', division: 'East' },
  { name: 'Boston Red Sox', conference: 'American League', division: 'East' },
  { name: 'Toronto Blue Jays', conference: 'American League', division: 'East' },
  { name: 'Tampa Bay Rays', conference: 'American League', division: 'East' },
  { name: 'Baltimore Orioles', conference: 'American League', division: 'East' },
  
  # American League Central
  { name: 'Cleveland Guardians', conference: 'American League', division: 'Central' },
  { name: 'Minnesota Twins', conference: 'American League', division: 'Central' },
  { name: 'Chicago White Sox', conference: 'American League', division: 'Central' },
  { name: 'Detroit Tigers', conference: 'American League', division: 'Central' },
  { name: 'Kansas City Royals', conference: 'American League', division: 'Central' },
  
  # American League West
  { name: 'Houston Astros', conference: 'American League', division: 'West' },
  { name: 'Texas Rangers', conference: 'American League', division: 'West' },
  { name: 'Seattle Mariners', conference: 'American League', division: 'West' },
  { name: 'Los Angeles Angels', conference: 'American League', division: 'West' },
  { name: 'Oakland Athletics', conference: 'American League', division: 'West' },
  
  # National League East
  { name: 'Atlanta Braves', conference: 'National League', division: 'East' },
  { name: 'Philadelphia Phillies', conference: 'National League', division: 'East' },
  { name: 'New York Mets', conference: 'National League', division: 'East' },
  { name: 'Miami Marlins', conference: 'National League', division: 'East' },
  { name: 'Washington Nationals', conference: 'National League', division: 'East' },
  
  # National League Central
  { name: 'Milwaukee Brewers', conference: 'National League', division: 'Central' },
  { name: 'Chicago Cubs', conference: 'National League', division: 'Central' },
  { name: 'Cincinnati Reds', conference: 'National League', division: 'Central' },
  { name: 'Pittsburgh Pirates', conference: 'National League', division: 'Central' },
  { name: 'St. Louis Cardinals', conference: 'National League', division: 'Central' },
  
  # National League West
  { name: 'Los Angeles Dodgers', conference: 'National League', division: 'West' },
  { name: 'San Francisco Giants', conference: 'National League', division: 'West' },
  { name: 'San Diego Padres', conference: 'National League', division: 'West' },
  { name: 'Arizona Diamondbacks', conference: 'National League', division: 'West' },
  { name: 'Colorado Rockies', conference: 'National League', division: 'West' }
]

mlb_teams.each do |team_data|
  Team.create!(team_data.merge(sport: mlb))
end

# サンプルチームデータ（NPB）
puts "Creating NPB teams..."

npb_teams = [
  # Central League
  { name: 'Yomiuri Giants', conference: 'Central League', division: 'Central' },
  { name: 'Hanshin Tigers', conference: 'Central League', division: 'Central' },
  { name: 'Chunichi Dragons', conference: 'Central League', division: 'Central' },
  { name: 'Hiroshima Toyo Carp', conference: 'Central League', division: 'Central' },
  { name: 'Yokohama DeNA BayStars', conference: 'Central League', division: 'Central' },
  { name: 'Tokyo Yakult Swallows', conference: 'Central League', division: 'Central' },
  
  # Pacific League
  { name: 'Fukuoka SoftBank Hawks', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Saitama Seibu Lions', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Hokkaido Nippon-Ham Fighters', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Tohoku Rakuten Golden Eagles', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Chiba Lotte Marines', conference: 'Pacific League', division: 'Pacific' },
  { name: 'Orix Buffaloes', conference: 'Pacific League', division: 'Pacific' }
]

npb_teams.each do |team_data|
  Team.create!(team_data.merge(sport: npb))
end

# サンプルチームデータ（NBA）
puts "Creating NBA teams..."

nba_teams = [
  # Eastern Conference - Atlantic
  { name: 'Boston Celtics', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Philadelphia 76ers', conference: 'Eastern', division: 'Atlantic' },
  { name: 'New York Knicks', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Brooklyn Nets', conference: 'Eastern', division: 'Atlantic' },
  { name: 'Toronto Raptors', conference: 'Eastern', division: 'Atlantic' },
  
  # Eastern Conference - Central
  { name: 'Milwaukee Bucks', conference: 'Eastern', division: 'Central' },
  { name: 'Cleveland Cavaliers', conference: 'Eastern', division: 'Central' },
  { name: 'Chicago Bulls', conference: 'Eastern', division: 'Central' },
  { name: 'Indiana Pacers', conference: 'Eastern', division: 'Central' },
  { name: 'Detroit Pistons', conference: 'Eastern', division: 'Central' },
  
  # Eastern Conference - Southeast
  { name: 'Miami Heat', conference: 'Eastern', division: 'Southeast' },
  { name: 'Atlanta Hawks', conference: 'Eastern', division: 'Southeast' },
  { name: 'Orlando Magic', conference: 'Eastern', division: 'Southeast' },
  { name: 'Charlotte Hornets', conference: 'Eastern', division: 'Southeast' },
  { name: 'Washington Wizards', conference: 'Eastern', division: 'Southeast' },
  
  # Western Conference - Northwest
  { name: 'Denver Nuggets', conference: 'Western', division: 'Northwest' },
  { name: 'Minnesota Timberwolves', conference: 'Western', division: 'Northwest' },
  { name: 'Oklahoma City Thunder', conference: 'Western', division: 'Northwest' },
  { name: 'Portland Trail Blazers', conference: 'Western', division: 'Northwest' },
  { name: 'Utah Jazz', conference: 'Western', division: 'Northwest' },
  
  # Western Conference - Pacific
  { name: 'Los Angeles Lakers', conference: 'Western', division: 'Pacific' },
  { name: 'Golden State Warriors', conference: 'Western', division: 'Pacific' },
  { name: 'Phoenix Suns', conference: 'Western', division: 'Pacific' },
  { name: 'Los Angeles Clippers', conference: 'Western', division: 'Pacific' },
  { name: 'Sacramento Kings', conference: 'Western', division: 'Pacific' },
  
  # Western Conference - Southwest
  { name: 'Dallas Mavericks', conference: 'Western', division: 'Southwest' },
  { name: 'Memphis Grizzlies', conference: 'Western', division: 'Southwest' },
  { name: 'New Orleans Pelicans', conference: 'Western', division: 'Southwest' },
  { name: 'Houston Rockets', conference: 'Western', division: 'Southwest' },
  { name: 'San Antonio Spurs', conference: 'Western', division: 'Southwest' }
]

nba_teams.each do |team_data|
  Team.create!(team_data.merge(sport: nba))
end

# サンプルチームデータ（NFL）
puts "Creating NFL teams..."

nfl_teams = [
  # AFC East
  { name: 'New England Patriots', conference: 'AFC', division: 'East' },
  { name: 'Buffalo Bills', conference: 'AFC', division: 'East' },
  { name: 'Miami Dolphins', conference: 'AFC', division: 'East' },
  { name: 'New York Jets', conference: 'AFC', division: 'East' },
  
  # AFC North
  { name: 'Pittsburgh Steelers', conference: 'AFC', division: 'North' },
  { name: 'Baltimore Ravens', conference: 'AFC', division: 'North' },
  { name: 'Cleveland Browns', conference: 'AFC', division: 'North' },
  { name: 'Cincinnati Bengals', conference: 'AFC', division: 'North' },
  
  # AFC South
  { name: 'Tennessee Titans', conference: 'AFC', division: 'South' },
  { name: 'Indianapolis Colts', conference: 'AFC', division: 'South' },
  { name: 'Jacksonville Jaguars', conference: 'AFC', division: 'South' },
  { name: 'Houston Texans', conference: 'AFC', division: 'South' },
  
  # AFC West
  { name: 'Kansas City Chiefs', conference: 'AFC', division: 'West' },
  { name: 'Las Vegas Raiders', conference: 'AFC', division: 'West' },
  { name: 'Los Angeles Chargers', conference: 'AFC', division: 'West' },
  { name: 'Denver Broncos', conference: 'AFC', division: 'West' },
  
  # NFC East
  { name: 'Dallas Cowboys', conference: 'NFC', division: 'East' },
  { name: 'Philadelphia Eagles', conference: 'NFC', division: 'East' },
  { name: 'New York Giants', conference: 'NFC', division: 'East' },
  { name: 'Washington Commanders', conference: 'NFC', division: 'East' },
  
  # NFC North
  { name: 'Green Bay Packers', conference: 'NFC', division: 'North' },
  { name: 'Detroit Lions', conference: 'NFC', division: 'North' },
  { name: 'Minnesota Vikings', conference: 'NFC', division: 'North' },
  { name: 'Chicago Bears', conference: 'NFC', division: 'North' },
  
  # NFC South
  { name: 'Tampa Bay Buccaneers', conference: 'NFC', division: 'South' },
  { name: 'New Orleans Saints', conference: 'NFC', division: 'South' },
  { name: 'Atlanta Falcons', conference: 'NFC', division: 'South' },
  { name: 'Carolina Panthers', conference: 'NFC', division: 'South' },
  
  # NFC West
  { name: 'San Francisco 49ers', conference: 'NFC', division: 'West' },
  { name: 'Los Angeles Rams', conference: 'NFC', division: 'West' },
  { name: 'Seattle Seahawks', conference: 'NFC', division: 'West' },
  { name: 'Arizona Cardinals', conference: 'NFC', division: 'West' }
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

# サンプル選手チーム関連データ
puts "Creating sample player-team relationships..."

# MLB選手のチーム所属
mlb_player = Player.by_sport(mlb.id).first
mlb_team = Team.by_sport(mlb.id).first
PlayerTeam.create!(
  player: mlb_player,
  team: mlb_team,
  start_date: '2023-01-01'
)

# NPB選手のチーム所属
npb_player = Player.by_sport(npb.id).first
npb_team = Team.by_sport(npb.id).first
PlayerTeam.create!(
  player: npb_player,
  team: npb_team,
  start_date: '2023-01-01'
)

# NBA選手のチーム所属
nba_player = Player.by_sport(nba.id).first
nba_team = Team.by_sport(nba.id).first
PlayerTeam.create!(
  player: nba_player,
  team: nba_team,
  start_date: '2023-01-01'
)

# NFL選手のチーム所属
nfl_player = Player.by_sport(nfl.id).first
nfl_team = Team.by_sport(nfl.id).first
PlayerTeam.create!(
  player: nfl_player,
  team: nfl_team,
  start_date: '2023-01-01'
)

puts "Created player-team relationships"

# サンプル記録データ（MLB）
puts "Creating sample MLB records..."

mlb_daily_record = DailyRecord.create!(
  player: mlb_player,
  team: mlb_team,
  sport: mlb,
  game_date: '2024-06-26',
  stats: {
    'at_bats' => 4,
    'hits' => 2,
    'home_runs' => 1,
    'rbis' => 3,
    'runs' => 2,
    'stolen_bases' => 0,
    'doubles' => 0,
    'triples' => 0,
    'walks' => 1,
    'strikeouts' => 1
  }
)

mlb_yearly_record = YearlyRecord.create!(
  player: mlb_player,
  team: mlb_team,
  sport: mlb,
  year: 2024,
  games_played: 150,
  stats: {
    'at_bats' => 600,
    'hits' => 180,
    'home_runs' => 30,
    'rbis' => 100,
    'runs' => 120,
    'stolen_bases' => 15,
    'doubles' => 35,
    'triples' => 5,
    'walks' => 80,
    'strikeouts' => 120
  }
)

# サンプル記録データ（NPB）
puts "Creating sample NPB records..."

npb_daily_record = DailyRecord.create!(
  player: npb_player,
  team: npb_team,
  sport: npb,
  game_date: '2024-06-26',
  stats: {
    'at_bats' => 4,
    'hits' => 1,
    'home_runs' => 0,
    'rbis' => 1,
    'runs' => 1,
    'stolen_bases' => 0,
    'doubles' => 0,
    'triples' => 0,
    'walks' => 0,
    'strikeouts' => 2
  }
)

npb_yearly_record = YearlyRecord.create!(
  player: npb_player,
  team: npb_team,
  sport: npb,
  year: 2024,
  games_played: 140,
  stats: {
    'at_bats' => 550,
    'hits' => 165,
    'home_runs' => 25,
    'rbis' => 90,
    'runs' => 110,
    'stolen_bases' => 10,
    'doubles' => 30,
    'triples' => 3,
    'walks' => 70,
    'strikeouts' => 100
  }
)

# サンプル記録データ（NBA）
puts "Creating sample NBA records..."

nba_daily_record = DailyRecord.create!(
  player: nba_player,
  team: nba_team,
  sport: nba,
  game_date: '2024-06-26',
  stats: {
    'points' => 25,
    'field_goals' => 10,
    'field_goal_attempts' => 18,
    'three_pointers' => 3,
    'three_point_attempts' => 7,
    'free_throws' => 2,
    'free_throw_attempts' => 3,
    'rebounds' => 8,
    'offensive_rebounds' => 2,
    'defensive_rebounds' => 6,
    'assists' => 7,
    'steals' => 2,
    'blocks' => 1,
    'turnovers' => 3,
    'fouls' => 2
  }
)

nba_yearly_record = YearlyRecord.create!(
  player: nba_player,
  team: nba_team,
  sport: nba,
  year: 2024,
  games_played: 82,
  stats: {
    'points' => 2000,
    'field_goals' => 750,
    'field_goal_attempts' => 1500,
    'three_pointers' => 150,
    'three_point_attempts' => 400,
    'free_throws' => 350,
    'free_throw_attempts' => 450,
    'rebounds' => 600,
    'offensive_rebounds' => 150,
    'defensive_rebounds' => 450,
    'assists' => 500,
    'steals' => 100,
    'blocks' => 50,
    'turnovers' => 200,
    'fouls' => 150
  }
)

# サンプル記録データ（NFL）
puts "Creating sample NFL records..."

nfl_daily_record = DailyRecord.create!(
  player: nfl_player,
  team: nfl_team,
  sport: nfl,
  game_date: '2024-06-26',
  stats: {
    'passing_yards' => 300,
    'passing_attempts' => 35,
    'passing_completions' => 25,
    'passing_touchdowns' => 3,
    'interceptions' => 1,
    'rushing_yards' => 20,
    'rushing_attempts' => 5,
    'rushing_touchdowns' => 0
  }
)

nfl_yearly_record = YearlyRecord.create!(
  player: nfl_player,
  team: nfl_team,
  sport: nfl,
  year: 2024,
  games_played: 17,
  stats: {
    'passing_yards' => 4500,
    'passing_attempts' => 600,
    'passing_completions' => 400,
    'passing_touchdowns' => 35,
    'interceptions' => 10,
    'rushing_yards' => 300,
    'rushing_attempts' => 80,
    'rushing_touchdowns' => 5
  }
)

puts "Created sample records for all sports"
puts "Seeding completed successfully!"
