require 'rails_helper'

RSpec.describe 'TennisScraper Rake tasks', type: :task do
  let(:wta_sport) { create(:sport, code: 'WTA', name: 'Women\'s Tennis Association') }
  let(:wta_team) { create(:team, sport: wta_sport, name: 'WTA Tour') }
  let(:scraper_service) { instance_double(TennisScraperService) }

  before do
    wta_sport
    wta_team
    allow(TennisScraperService).to receive(:new).and_return(scraper_service)
  end

  # Rakeタスクのリセット
  after do
    Rake::Task['tennis:scrape_wta_rankings'].reenable
    Rake::Task['tennis:test_scrape'].reenable
    Rake::Task['tennis:scrape_all'].reenable
  end

  describe 'tennis:scrape_wta_rankings' do
    context 'when scraping is successful' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: true,
          scraped_count: 100,
          saved_count: 95,
          last_updated: Time.current,
        })
      end

      it 'executes successfully and outputs results' do
        expect {
          Rake::Task['tennis:scrape_wta_rankings'].invoke
        }.to output(/✅ Scraping completed successfully!/).to_stdout
      end

      it 'outputs scraped and saved counts' do
        expect {
          Rake::Task['tennis:scrape_wta_rankings'].invoke
        }.to output(/📊 Scraped 100 players/).to_stdout
          .and output(/💾 Saved 95 players to database/).to_stdout
      end
    end

    context 'when scraping fails' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: false,
          error: 'Network error',
        })
      end

      it 'outputs error message and exits with error code' do
        expect {
          expect {
            Rake::Task['tennis:scrape_wta_rankings'].invoke
          }.to raise_error(SystemExit)
        }.to output(/❌ Scraping failed: Network error/).to_stdout
      end
    end
  end

  describe 'tennis:test_scrape' do
    context 'when test scraping is successful' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: true,
          scraped_count: 50,
          saved_count: 0, # Test mode doesn't save
          last_updated: Time.current,
        })
      end

      it 'executes successfully and outputs test results' do
        expect {
          Rake::Task['tennis:test_scrape'].invoke
        }.to output(/✅ Test successful!/).to_stdout
          .and output(/📊 Would scrape 50 players/).to_stdout
      end
    end

    context 'when test scraping fails' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: false,
          error: 'Test error',
        })
      end

      it 'outputs error message' do
        expect {
          Rake::Task['tennis:test_scrape'].invoke
        }.to output(/❌ Test failed: Test error/).to_stdout
      end
    end
  end

  describe 'tennis:scrape_all' do
    context 'when both WTA and ATP scraping are successful' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: true,
          scraped_count: 100,
          saved_count: 95,
          last_updated: Time.current,
        })
      end

      it 'executes WTA scraping successfully' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/✅ WTA: 95 players saved/).to_stdout
      end

      it 'outputs ATP not implemented message' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/⚠️  ATP scraping not implemented yet/).to_stdout
      end

      it 'outputs completion message' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/🎾 Tennis scraping completed!/).to_stdout
      end
    end

    context 'when WTA scraping fails' do
      before do
        allow(scraper_service).to receive(:scrape_wta_rankings).and_return({
          success: false,
          error: 'WTA error',
        })
      end

      it 'outputs WTA error message' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/❌ WTA failed: WTA error/).to_stdout
      end

      it 'continues with ATP section' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/--- ATP Rankings ---/).to_stdout
      end
    end
  end
end
