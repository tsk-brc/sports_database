require 'rails_helper'

RSpec.describe Api::PlayersController, type: :request do
  describe 'GET /api/players/:id' do
    let(:sport) { create(:sport, code: 'MLB', name: 'MLB') }
    let(:team) { create(:team, sport: sport) }
    let(:player) { create(:player, sport: sport, player_identifier: 'test_id') }

    before do
      today = Time.zone.today
      create(:player_team, player: player, team: team, start_date: today - 1, end_date: today + 1)
      create(:yearly_record, player: player, team: team, sport: sport, year: today.year)
      create(:daily_record, player: player, team: team, sport: sport, game_date: today)
      get "/api/players/#{player.id}"
      @json = response.parsed_body
    end

    it 'returns player info with correct name and sport' do
      expect(@json['name']).to eq(player.name)
      expect(@json['sport']).to be_present
    end

    it 'includes current_team, related_players, cross_sport_career_stats' do
      expect(@json['current_team']).to be_present
      expect(@json['related_players']).to be_an(Array)
      expect(@json).to have_key('cross_sport_career_stats')
    end
  end

  describe 'GET /api/players/related/:identifier' do
    let(:sport) { create(:sport, code: 'MLB', name: 'MLB') }
    let(:first_player) { create(:player, sport: sport, player_identifier: 'rel_id') }
    let(:second_player) { create(:player, sport: sport, player_identifier: 'rel_id') }

    it 'returns all players with the same player_identifier' do
      ids = [ first_player.id, second_player.id ]
      get '/api/players/related/rel_id'
      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json).to be_an(Array)
      expect(json.size).to eq(2)
      expect(json.map { |p| p['id'] }).to match_array(ids)
      expect(json.first).to include('name', 'sport', 'current_team', 'cross_sport_career_stats')
    end
  end

  describe 'GET /api/players' do
    before do
      today = Time.zone.today
      mlb = create(:sport, code: 'MLB', name: 'MLB')
      npb = create(:sport, code: 'NPB', name: 'NPB')
      team1 = create(:team, name: 'Yankees', sport: mlb)
      team2 = create(:team, name: 'Giants', sport: npb)
      player1 = create(:player, name: 'Shohei Ohtani', sport: mlb)
      player2 = create(:player, name: 'Yoshinobu Yamamoto', sport: npb)
      create(:player_team, player: player1, team: team1, start_date: today - 1, end_date: today + 1)
      create(:player_team, player: player2, team: team2, start_date: today - 1, end_date: today + 1)
      create(:yearly_record, player: player1, team: team1, sport: mlb, year: today.year)
      create(:yearly_record, player: player2, team: team2, sport: npb, year: today.year)
      create(:daily_record, player: player1, team: team1, sport: mlb, game_date: today)
      create(:daily_record, player: player2, team: team2, sport: npb, game_date: today)
      get '/api/players'
      @json = response.parsed_body
    end

    it 'returns an array of players' do
      expect(@json).to be_an(Array)
    end

    it 'includes expected keys in player' do
      expect(@json.first).to include('name', 'sport', 'current_team', 'related_players')
    end
  end
end
