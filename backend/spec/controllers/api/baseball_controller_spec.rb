require 'rails_helper'

RSpec.describe Api::BaseballController, type: :request do
  describe 'GET /api/baseball' do
    before do
      # MLB, NPBスポーツ・チーム・選手・記録をFactoryBotで作成
      mlb = create(:sport, code: 'MLB', name: 'MLB')
      npb = create(:sport, code: 'NPB', name: 'NPB')
      team1 = create(:team, name: 'Yankees', sport: mlb)
      team2 = create(:team, name: 'Giants', sport: npb)
      player1 = create(:player, name: 'Shohei Ohtani', sport: mlb)
      player2 = create(:player, name: 'Yoshinobu Yamamoto', sport: npb)
      create(:player_team, player: player1, team: team1, start_date: Date.new(2023, 1, 1), end_date: Date.new(2023, 12, 31))
      create(:player_team, player: player2, team: team2, start_date: Date.new(2023, 1, 1), end_date: Date.new(2023, 12, 31))
      create(:yearly_record, player: player1, team: team1, sport: mlb, year: 2023)
      create(:yearly_record, player: player2, team: team2, sport: npb, year: 2023)
      create(:daily_record, player: player1, team: team1, sport: mlb, game_date: Date.new(2023, 6, 1))
      create(:daily_record, player: player2, team: team2, sport: npb, game_date: Date.new(2023, 6, 1))
      get '/api/baseball'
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
  end
end
