require 'rails_helper'

RSpec.describe 'Tennis scraper routes', type: :routing do
  describe 'tennis scraper routes' do
    it 'routes POST /api/tennis_scraper/scrape_wta_rankings to tennis_scraper#scrape_wta_rankings' do
      expect(post: '/api/tennis_scraper/scrape_wta_rankings').to route_to(
        controller: 'api/tennis_scraper',
        action: 'scrape_wta_rankings'
      )
    end

    it 'routes GET /api/tennis_scraper/status to tennis_scraper#scrape_status' do
      expect(get: '/api/tennis_scraper/status').to route_to(
        controller: 'api/tennis_scraper',
        action: 'scrape_status'
      )
    end
  end

  describe 'API namespace' do
    it 'routes are under the api namespace' do
      expect(post: '/api/tennis_scraper/scrape_wta_rankings').to route_to(
        controller: 'api/tennis_scraper',
        action: 'scrape_wta_rankings'
      )
    end

    it 'routes are under the tennis_scraper namespace' do
      expect(get: '/api/tennis_scraper/status').to route_to(
        controller: 'api/tennis_scraper',
        action: 'scrape_status'
      )
    end
  end

  describe 'route helpers' do
    it 'generates the correct path for scrape_wta_rankings' do
      expect(scrape_wta_rankings_api_tennis_scraper_index_path).to eq('/api/tennis_scraper/scrape_wta_rankings')
    end

    it 'generates the correct path for scrape_status' do
      expect(status_api_tennis_scraper_index_path).to eq('/api/tennis_scraper/status')
    end
  end
end 