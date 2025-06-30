require 'rails_helper'

RSpec.describe Api::FootballController, type: :controller do
  describe 'GET #index' do
    let!(:nfl_sport) { create(:sport, code: 'NFL', name: 'NFL') }
    let!(:nfl_team) { create(:team, sport: nfl_sport, name: 'Kansas City Chiefs', conference: 'AFC', division: 'West') }
    let!(:nfl_player) { create(:player, sport: nfl_sport, name: 'Patrick Mahomes', position: 'QB') }
    let(:nfl_player_team) { create(:player_team, player: nfl_player, team: nfl_team, start_date: '2017-01-01', end_date: nil) }
    let(:nfl_record) {
      create(:yearly_record, :with_football_stats, player: nfl_player, team: nfl_team, sport: nfl_sport, year: 2023, games_played: 16, stats: {
        'passing_yards' => 4800,
        'passing_attempts' => 650,
        'passing_completions' => 420,
        'passing_touchdowns' => 35,
        'interceptions' => 12,
        'rushing_yards' => 150,
        'rushing_attempts' => 50,
        'rushing_touchdowns' => 2,
      })
    }

    before do
      nfl_player_team # 明示的に参照して生成
      nfl_record # 明示的に参照して生成
      get :index
    end

    it 'returns http success' do
      expect(response).to have_http_status(:success)
    end

    it 'returns JSON response' do
      expect(response.content_type).to include('application/json')
    end

    it 'includes NFL players' do
      json_response = response.parsed_body
      expect(json_response['players']).to be_present
      expect(json_response['players'].first['name']).to eq('Patrick Mahomes')
    end

    it 'includes NFL teams' do
      json_response = response.parsed_body
      expect(json_response['teams']).to be_present
      expect(json_response['teams'].first['name']).to eq('Kansas City Chiefs')
    end

    it 'includes NFL yearly records' do
      json_response = response.parsed_body
      expect(json_response['yearly_records']).to be_present
      expect(json_response['yearly_records'].first['year']).to eq(2023)
      expect(json_response['yearly_records'].first['player_id']).to eq(nfl_player.id)
      expect(json_response['yearly_records'].first['team_id']).to eq(nfl_team.id)
    end

    it 'only includes NFL data' do
      # 他のスポーツのデータが混入していないことを確認
      json_response = response.parsed_body
      players = json_response['players']
      teams = json_response['teams']
      records = json_response['yearly_records']

      expect(players.all? { |p| p['sport']['code'] == 'NFL' }).to be true
      expect(teams.all? { |t| t['sport_id'] == nfl_sport.id }).to be true
      expect(records.all? { |r| r['sport_id'] == nfl_sport.id }).to be true
    end
  end
end
