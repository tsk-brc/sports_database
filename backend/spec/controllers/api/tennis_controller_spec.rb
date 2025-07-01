require 'rails_helper'

RSpec.describe Api::TennisController, type: :controller do
  describe 'GET #index' do
    let!(:atp_sport) { create(:sport, code: 'ATP', name: 'ATP') }
    let!(:wta_sport) { create(:sport, code: 'WTA', name: 'WTA') }
    let!(:atp_team) { create(:team, sport: atp_sport, name: 'Team ATP', conference: 'World', division: 'A') }
    let!(:wta_team) { create(:team, sport: wta_sport, name: 'Team WTA', conference: 'World', division: 'B') }
    let!(:atp_player) { create(:player, sport: atp_sport, name: 'Novak Djokovic', position: 'Singles') }
    let!(:wta_player) { create(:player, sport: wta_sport, name: 'Iga Swiatek', position: 'Singles') }

    before do
      create(:player_team, player: atp_player, team: atp_team, start_date: '2020-01-01', end_date: nil)
      create(:player_team, player: wta_player, team: wta_team, start_date: '2021-01-01', end_date: nil)
      create(:yearly_record, player: atp_player, team: atp_team, sport: atp_sport, year: 2023, games_played: 20, stats: {
        'matches_played' => 20,
        'matches_won' => 18,
        'matches_lost' => 2,
        'titles' => 3,
      })
      create(:yearly_record, player: wta_player, team: wta_team, sport: wta_sport, year: 2023, games_played: 22, stats: {
        'matches_played' => 22,
        'matches_won' => 19,
        'matches_lost' => 3,
        'titles' => 2,
      })
      get :index
    end

    it 'returns http success' do
      expect(response).to have_http_status(:success)
    end

    it 'returns JSON response' do
      expect(response.content_type).to include('application/json')
    end

    it 'includes ATP and WTA players' do
      json_response = response.parsed_body
      expect(json_response['players']).to be_present
      expect(json_response['players'].map { |p| p['name'] }).to include('Novak Djokovic', 'Iga Swiatek')
    end

    it 'includes ATP and WTA teams' do
      json_response = response.parsed_body
      expect(json_response['teams']).to be_present
      expect(json_response['teams'].map { |t| t['name'] }).to include('Team ATP', 'Team WTA')
    end

    it 'includes ATP and WTA yearly records' do
      json_response = response.parsed_body
      expect(json_response['yearly_records']).to be_present
      expect(json_response['yearly_records'].map { |r| r['year'] }).to include(2023)
      expect(json_response['yearly_records'].map { |r| r['player_id'] }).to include(atp_player.id, wta_player.id)
      expect(json_response['yearly_records'].map { |r| r['team_id'] }).to include(atp_team.id, wta_team.id)
    end

    it 'only includes ATP/WTA data' do
      json_response = response.parsed_body
      players = json_response['players']
      teams = json_response['teams']
      records = json_response['yearly_records']

      expect(players.all? { |p| %w(ATP WTA).include?(p['sport']['code']) }).to be true
      expect(teams.all? { |t| [ atp_sport.id, wta_sport.id ].include?(t['sport_id']) }).to be true
      expect(records.all? { |r| [ atp_sport.id, wta_sport.id ].include?(r['sport_id']) }).to be true
    end
  end
end
