require 'rails_helper'

RSpec.describe HomeController, type: :controller do
  describe 'GET #index' do
    let(:sport) { create(:sport, :mlb) }
    let(:player) { create(:player, sport: sport) }
    let(:team) { create(:team, sport: sport) }

    before do
      # Create PlayerTeam association first
      create(:player_team, player: player, team: team, start_date: Date.new(2010, 1, 1), end_date: Date.new(2030, 12, 31))

      # Create records after PlayerTeam association exists
      create(:daily_record, sport: sport, player: player, team: team)
      create(:yearly_record, sport: sport, player: player, team: team)
    end

    it 'returns http success' do
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'returns JSON response' do
      get :index
      expect(response.content_type).to include('application/json')
    end

    it 'returns sports and statistics keys' do
      get :index
      json_response = response.parsed_body

      expect(json_response).to have_key('sports')
      expect(json_response).to have_key('statistics')
    end

    it 'returns statistics with required keys' do
      get :index
      json_response = response.parsed_body

      expect(json_response['statistics']).to have_key('players_count')
      expect(json_response['statistics']).to have_key('teams_count')
      expect(json_response['statistics']).to have_key('daily_records_count')
      expect(json_response['statistics']).to have_key('yearly_records_count')
    end

    it 'includes sports data in response' do
      get :index
      json_response = response.parsed_body

      expect(json_response['sports']).to be_an(Array)
      expect(json_response['sports'].first).to have_key('id')
      expect(json_response['sports'].first).to have_key('name')
      expect(json_response['sports'].first).to have_key('code')
      expect(json_response['sports'].first).to have_key('description')
    end

    it 'returns correct statistics counts' do
      get :index
      json_response = response.parsed_body

      expect(json_response['statistics']['players_count']).to eq(1)
      expect(json_response['statistics']['teams_count']).to eq(1)
      expect(json_response['statistics']['daily_records_count']).to eq(1)
      expect(json_response['statistics']['yearly_records_count']).to eq(1)
    end
  end
end
