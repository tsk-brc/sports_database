require 'rails_helper'

RSpec.describe Api::TennisScraperController, type: :controller do
  let(:wta_sport) { create(:sport, code: 'WTA', name: 'Women\'s Tennis Association') }
  let(:wta_team) { create(:team, sport: wta_sport, name: 'WTA Tour') }
  let(:wta_player) { create(:player, sport: wta_sport, name: 'Test Player') }

  before do
    wta_sport
    wta_team
    wta_player
  end

  describe 'POST #scrape_wta_rankings' do
    context 'when scraping is successful' do
      before do
        allow_any_instance_of(TennisScraperService).to receive(:scrape_wta_rankings).and_return({
          success: true,
          scraped_count: 100,
          saved_count: 95,
          last_updated: Time.current
        })
      end

      it 'returns success response' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['message']).to eq('WTA rankings scraped successfully')
        expect(json_response['data']['scraped_count']).to eq(100)
        expect(json_response['data']['saved_count']).to eq(95)
        expect(json_response['data']['last_updated']).to be_present
      end
    end

    context 'when scraping fails' do
      before do
        allow_any_instance_of(TennisScraperService).to receive(:scrape_wta_rankings).and_return({
          success: false,
          error: 'Network error'
        })
      end

      it 'returns error response' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be false
        expect(json_response['error']).to eq('Network error')
      end
    end

    context 'when service raises an exception' do
      before do
        allow_any_instance_of(TennisScraperService).to receive(:scrape_wta_rankings).and_raise(StandardError, 'Unexpected error')
      end

      it 'returns internal server error' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:internal_server_error)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be false
        expect(json_response['error']).to include('Internal server error')
      end
    end

    context 'in production environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(false)
      end

      it 'requires authentication' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:unauthorized)
        json_response = JSON.parse(response.body)
        expect(json_response['error']).to eq('Unauthorized')
      end
    end
  end

  describe 'GET #scrape_status' do
    let!(:yearly_record) do
      create(:yearly_record,
        player: wta_player,
        team: wta_team,
        sport: wta_sport,
        year: 2025,
        stats: { 'wta_ranking' => 1, 'ranking_date' => '2025-07-02' }
      )
    end

    context 'when WTA sport exists' do
      it 'returns status information' do
        get :scrape_status

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['data']['total_wta_players']).to eq(1)
        expect(json_response['data']['latest_player_update']).to be_present
        expect(json_response['data']['latest_record_update']).to be_present
        expect(json_response['data']['has_ranking_data']).to be true
      end
    end

    context 'when WTA sport does not exist' do
      before do
        Sport.where(code: 'WTA').destroy_all
      end

      it 'returns not found error' do
        get :scrape_status

        expect(response).to have_http_status(:not_found)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be false
        expect(json_response['error']).to eq('WTA sport not found')
      end
    end

    context 'when no ranking data exists' do
      before do
        YearlyRecord.destroy_all
      end

      it 'returns status with no ranking data' do
        get :scrape_status

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['data']['has_ranking_data']).to be false
        expect(json_response['data']['latest_record_update']).to be_nil
      end
    end
  end

  describe 'authentication' do
    context 'in development environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(true)
      end

      it 'allows access without authentication' do
        post :scrape_wta_rankings

        expect(response).not_to have_http_status(:unauthorized)
      end
    end

    context 'in production environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(false)
      end

      it 'requires authentication for scrape action' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:unauthorized)
      end

      it 'allows access to status without authentication' do
        get :scrape_status

        expect(response).not_to have_http_status(:unauthorized)
      end
    end
  end
end 