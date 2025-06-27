require 'rails_helper'

RSpec.describe Api::BasketballController, type: :request do
  describe 'GET /api/basketball' do
    before do
      nba = create(:sport, code: 'NBA', name: 'NBA')
      bleague = create(:sport, code: 'B.LEAGUE', name: 'B.LEAGUE')
      team1 = create(:team, name: 'Lakers', sport: nba)
      team2 = create(:team, name: 'Alvark Tokyo', sport: bleague)
      player1 = create(:player, name: 'LeBron James', sport: nba)
      player2 = create(:player, name: 'Yudai Baba', sport: bleague)
      create(:player_team, player: player1, team: team1, start_date: Date.new(2023, 1, 1), end_date: Date.new(2023, 12, 31))
      create(:player_team, player: player2, team: team2, start_date: Date.new(2023, 1, 1), end_date: Date.new(2023, 12, 31))
      create(:yearly_record, :with_basketball_stats, player: player1, team: team1, sport: nba, year: 2023)
      create(:yearly_record, :with_basketball_stats, player: player2, team: team2, sport: bleague, year: 2023)
      create(:daily_record, :with_basketball_stats, player: player1, team: team1, sport: nba, game_date: Date.new(2023, 6, 1))
      create(:daily_record, :with_basketball_stats, player: player2, team: team2, sport: bleague, game_date: Date.new(2023, 6, 1))
      get '/api/basketball'
      @json = response.parsed_body
    end

    it 'returns arrays for players, teams, yearly_records, daily_records' do
      expect(@json['players']).to be_an(Array)
      expect(@json['teams']).to be_an(Array)
      expect(@json['yearly_records']).to be_an(Array)
      expect(@json['daily_records']).to be_an(Array)
    end

    it 'includes expected keys in players' do
      expect(@json['players'].first).to include('name', 'sport', 'current_team', 'related_players')
    end

    it 'includes NBA and B.LEAGUE players' do
      names = @json['players'].map { |p| p['name'] }
      expect(names).to include('LeBron James', 'Yudai Baba')
    end

    it 'includes NBA and B.LEAGUE teams' do
      names = @json['teams'].map { |t| t['name'] }
      expect(names).to include('Lakers', 'Alvark Tokyo')
    end
  end
end
