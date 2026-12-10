require 'rails_helper'

RSpec.describe Api::TennisScraperController, type: :controller do
  let(:wta_sport) { create(:sport, code: 'WTA', name: 'Women\'s Tennis Association') }
  let(:wta_team) { create(:team, sport: wta_sport, name: 'WTA Tour') }
  let(:wta_player) { create(:player, sport: wta_sport, name: 'Test Player') }
  let(:scraper_service) { instance_double(TennisScraperService) }

  before do
    wta_sport
    wta_team
    wta_player
    allow(Rails.env).to receive(:development?).and_return(true)
    allow(TennisScraperService).to receive(:new).and_return(scraper_service)
  end

  describe 'POST #scrape_wta_rankings' do
    context 'when scraping is successful' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: true,
          scraped_count: 100,
          saved_count: 95,
          last_updated: Time.current,
        })
      end

      it 'returns success response with correct status' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:ok)
      end

      it 'returns success response with correct data' do
        post :scrape_wta_rankings

        json_response = response.parsed_body
        expect(json_response['success']).to be true
        expect(json_response['message']).to eq('WTA rankings scraped successfully')
      end

      it 'returns success response with correct counts' do
        post :scrape_wta_rankings

        json_response = response.parsed_body
        expect(json_response['data']['scraped_count']).to eq(100)
        expect(json_response['data']['saved_count']).to eq(95)
        expect(json_response['data']['last_updated']).to be_present
      end
    end

    context 'when scraping fails' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: false,
          error: 'Network error',
        })
      end

      it 'returns error response' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:unprocessable_content)
        json_response = response.parsed_body
        expect(json_response['success']).to be false
        expect(json_response['error']).to eq('Network error')
      end
    end

    context 'when service raises an exception' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_raise(StandardError, 'Unexpected error')
      end

      it 'returns internal server error' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:internal_server_error)
        json_response = response.parsed_body
        expect(json_response['success']).to be false
        expect(json_response['error']).to include('Internal server error')
      end
    end

    context 'when in production environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(false)
      end

      it 'requires authentication' do
        post :scrape_wta_rankings

        expect(response).to have_http_status(:unauthorized)
        json_response = response.parsed_body
        expect(json_response['error']).to eq('Unauthorized')
      end
    end
  end

  describe 'GET #scrape_status' do
    let(:yearly_record) do
      create(:yearly_record,
        player: wta_player,
        team: wta_team,
        sport: wta_sport,
        year: 2025,
        stats: { 'wta_ranking' => 1, 'ranking_date' => '2025-07-02', 'matches_played' => 20, 'matches_won' => 15 },
        updated_at: Time.current
      )
    end

    before do
      yearly_record # 明示的に参照して生成
    end

    context 'when WTA sport exists' do
      before do
        yearly_record
      end

      it 'returns status information with correct response' do
        get :scrape_status

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body
        expect(json_response['success']).to be true
      end

            it 'returns status information with correct data' do
        get :scrape_status

        json_response = response.parsed_body
        expect(json_response['data']['wta']['total_players']).to eq(1)
        expect(json_response['data']['wta']['has_ranking_data']).to be true
      end

      it 'returns status information with timestamps' do
        get :scrape_status

        json_response = response.parsed_body
        expect(json_response['data']['wta']['latest_player_update']).to be_present
        expect(json_response['data']['wta']['latest_record_update']).to be_present
      end
    end

    context 'when WTA sport does not exist' do
      before do
        Sport.where(code: 'WTA').destroy_all
      end

      it 'returns not found error' do
        get :scrape_status

        expect(response).to have_http_status(:not_found)
        json_response = response.parsed_body
        expect(json_response['success']).to be false
        expect(json_response['error']).to eq('No tennis sports found')
      end
    end

    context 'when no ranking data exists' do
      before do
        YearlyRecord.destroy_all
      end

      it 'returns status with no ranking data' do
        get :scrape_status

        expect(response).to have_http_status(:ok)
        json_response = response.parsed_body
        expect(json_response['data']['wta']['has_ranking_data']).to be_nil
        expect(json_response['data']['wta']['latest_record_update']).to be_nil
      end
    end
  end

  describe 'authentication' do
    context 'when in development environment' do
      before do
        allow(Rails.env).to receive(:development?).and_return(true)
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: true,
          scraped_count: 10,
          saved_count: 8,
          last_updated: Time.current,
        })
      end

      it 'allows access without authentication' do
        post :scrape_wta_rankings

        expect(response).not_to have_http_status(:unauthorized)
      end
    end

    context 'when in production environment' do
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
