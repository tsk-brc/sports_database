require 'rails_helper'
require 'rake'

RSpec.describe 'Tennis scraper integration', type: :request do
  before do
    Rake.application.load_rakefile
wta_sport
    wta_team
  end

  let(:wta_sport) { create(:sport, code: 'WTA', name: 'Women\'s Tennis Association') }
  let(:wta_team) { create(:team, sport: wta_sport, name: 'WTA Tour') }


  describe 'API endpoints' do
    describe 'GET /api/tennis_scraper/status' do
      it 'returns status information' do
        get '/api/tennis_scraper/status'

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)
        expect(json_response['success']).to be true
        expect(json_response['data']['wta']['total_players']).to eq(0)
        expect(json_response['data']['wta']['has_ranking_data']).to be_nil
      end

      context 'when players exist' do
        before do
          wta_player = create(:player, sport: wta_sport, name: 'Test Player')
          yearly_record = create(:yearly_record, player: wta_player, team: wta_team, sport: wta_sport, year: 2025, stats: { 'wta_ranking' => 1, 'ranking_date' => '2025-07-02', 'matches_played' => 20, 'matches_won' => 15 }, updated_at: Time.current)
          yearly_record # 明示的に参照して生成
        end

        it 'returns correct player count and ranking data status' do
          get '/api/tennis_scraper/status'

          expect(response).to have_http_status(:ok)
          json_response = JSON.parse(response.body)
          expect(json_response['data']['wta']['total_players']).to eq(1)
          expect(json_response['data']['wta']['has_ranking_data']).to be true
        end
      end

      context 'when no ranking data exists' do
        before do
          YearlyRecord.destroy_all
        end

        it 'returns status with no ranking data' do
          get '/api/tennis_scraper/status'
          json_response = JSON.parse(response.body)
          expect(json_response['data']['wta']['has_ranking_data']).to be_nil
        end
      end
    end

    describe 'POST /api/tennis_scraper/scrape_wta_rankings' do
      context 'when in development environment' do
        before do
          allow(Rails.env).to receive(:development?).and_return(true)
          scraper_service = instance_double(TennisScraperService)
          allow(TennisScraperService).to receive(:new).and_return(scraper_service)
          allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
            success: true,
            scraped_count: 10,
            saved_count: 8,
            last_updated: Time.current,
          })
        end

        it 'allows access without authentication' do
          post '/api/tennis_scraper/scrape_wta_rankings'

          expect(response).to have_http_status(:ok)
          json_response = JSON.parse(response.body)
          expect(json_response['success']).to be true
        end
      end

      context 'when in production environment' do
        before do
          allow(Rails.env).to receive(:development?).and_return(false)
        end

        it 'requires authentication' do
          post '/api/tennis_scraper/scrape_wta_rankings'

          expect(response).to have_http_status(:unauthorized)
        end
      end
    end
  end

  describe 'Rake task integration' do
    it 'can execute scrape_wta_rankings task' do
      scraper_service = instance_double(TennisScraperService)
      allow(TennisScraperService).to receive(:new).and_return(scraper_service)
      allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
        success: true,
        scraped_count: 5,
        saved_count: 5,
        last_updated: Time.current,
      })

      expect {
        Rake::Task['tennis:scrape_wta_rankings'].invoke
      }.to output(/✅ Scraping completed successfully!/).to_stdout

      Rake::Task['tennis:scrape_wta_rankings'].reenable
    end

    it 'can execute test_scrape task' do
      scraper_service = instance_double(TennisScraperService)
      allow(TennisScraperService).to receive(:new).and_return(scraper_service)
      allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
        success: true,
        scraped_count: 3,
        saved_count: 0,
        last_updated: Time.current,
      })

      expect {
        Rake::Task['tennis:test_scrape'].invoke
      }.to output(/✅ Test successful!/).to_stdout

      Rake::Task['tennis:test_scrape'].reenable
    end
  end

  describe 'Service integration' do
    let(:mock_html) do
      <<~HTML
        <table>
          <tr>
            <td>1</td>
            <td><a href="#">Aryna Sabalenka</a></td>
            <td>BLR</td>
            <td>1998-05-05</td>
          </tr>
          <tr>
            <td>2</td>
            <td><a href="#">Coco Gauff</a></td>
            <td>USA</td>
            <td>2004-03-13</td>
          </tr>
        </table>
      HTML
    end

    it 'can scrape and save real data: result values' do
      response_double = instance_double(Net::HTTPResponse, is_a?: true, body: mock_html)
      allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      service = TennisScraperService.new
      result = service.scrape_wta_rankings
      expect(result[:success]).to be true
      expect(result[:scraped_count]).to eq(2)
      expect(result[:saved_count]).to eq(2)
    end

    it 'can scrape and save real data: player and team' do
      response_double = instance_double(Net::HTTPResponse, is_a?: true, body: mock_html)
      allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      service = TennisScraperService.new
      service.scrape_wta_rankings
      expect(Player.count).to eq(2)
      expect(PlayerTeam.count).to eq(2)
      player = Player.find_by(name: 'Aryna Sabalenka')
      expect(player).to be_present
      expect(player.sport).to eq(wta_sport)
      expect(player.player_identifier).to eq('aryna-sabalenka-blr')
    end

    it 'handles invalid HTML gracefully' do
      response_double = instance_double(Net::HTTPResponse, is_a?: true, body: '<invalid>html</invalid>')
      allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      service = TennisScraperService.new
      result = service.scrape_wta_rankings
      expect(result[:success]).to be true
      expect(result[:scraped_count]).to eq(0)
      expect(result[:saved_count]).to eq(0)
    end
  end

  describe 'Error handling' do
    it 'handles network errors gracefully' do
      allow(Net::HTTP).to receive(:get_response).and_raise(Net::HTTPError, 'Network error')

      service = TennisScraperService.new
      result = service.scrape_wta_rankings

      expect(result[:success]).to be false
      expect(result[:error]).to include('Failed to fetch page')
    end

    it 'maintains data integrity across multiple scrapes' do
      mock_html = '<table><tr><td>1</td><td><a href="#">Test Player</a></td><td>USA</td><td>1990-01-01</td></tr></table>'
      response_double = instance_double(Net::HTTPResponse, is_a?: true, body: mock_html)
      allow(Net::HTTP).to receive(:get_response).and_return(response_double)
      service = TennisScraperService.new
      # First scrape
      result1 = service.scrape_wta_rankings
      expect(result1[:saved_count]).to eq(1)
      # Second scrape (should update existing, not create duplicates)
      result2 = service.scrape_wta_rankings
      expect(result2[:saved_count]).to eq(1)
      # Verify no duplicates
      expect(Player.count).to eq(1)
      expect(PlayerTeam.count).to eq(1)
    end
  end
end
