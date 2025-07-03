require 'rails_helper'
require 'rake'

RSpec.describe 'TennisScraper Rake tasks', type: :task do
  before do
    Rake.application.load_rakefile
    wta_sport
    wta_team
    Rake::Task['tennis:scrape_wta_rankings'].reenable
  end

  let(:wta_sport) { create(:sport, code: 'WTA', name: 'Women\'s Tennis Association') }
  let(:wta_team) { create(:team, sport: wta_sport, name: 'WTA Tour') }
  let(:scraper_service) { instance_double(TennisScraperService) }

  # Rakeタスクのリセット
  after do
    Rake::Task['tennis:scrape_wta_rankings'].reenable
    Rake::Task['tennis:test_scrape'].reenable
    Rake::Task['tennis:scrape_all'].reenable
  end

  describe 'tennis:scrape_wta_rankings' do
    context 'when scraping is successful' do
      before do
        allow(TennisScraperService).to receive(:new).and_return(instance_double(TennisScraperService, scrape_wta_rankings: { success: true, scraped_count: 100, saved_count: 95, last_updated: Time.current }))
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
      end
    end

    context 'when scraping fails' do
      before do
        allow(TennisScraperService).to receive(:new).and_return(instance_double(TennisScraperService, scrape_wta_rankings: { success: false, error: 'WTA error' }))
        allow(Kernel).to receive(:exit).and_raise(SystemExit)
      end

      it 'outputs error message and exits with error code' do
        expect {
          Rake::Task['tennis:scrape_wta_rankings'].invoke
        }.to raise_error(SystemExit)
      end
    end
  end

  describe 'tennis:test_scrape' do
    context 'when test scraping is successful' do
      before do
        allow(TennisScraperService).to receive(:new).and_return(instance_double(TennisScraperService, scrape_wta_rankings: { success: true, scraped_count: 50, saved_count: 0, last_updated: Time.current }))
      end

      it 'executes successfully and outputs test results' do
        expect {
          Rake::Task['tennis:test_scrape'].invoke
        }.to output(/✅ Test successful!/).to_stdout
      end
    end

    context 'when test scraping fails' do
      before do
        allow(TennisScraperService).to receive(:new).and_return(instance_double(TennisScraperService, scrape_wta_rankings: { success: false, error: 'Test error' }))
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
        scraper = instance_double(TennisScraperService)
        allow(scraper).to receive_messages(scrape_wta_rankings: { success: true, scraped_count: 100, saved_count: 95, last_updated: Time.current }, scrape_atp_rankings: { success: true, scraped_count: 150, saved_count: 140, last_updated: Time.current })
        allow(TennisScraperService).to receive(:new).and_return(scraper)
      end

      it 'executes WTA scraping successfully' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/✅ WTA: 95 players saved/).to_stdout
      end

      it 'executes ATP scraping successfully' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/✅ ATP: 140 players saved/).to_stdout
      end

      it 'outputs completion message' do
        expect {
          Rake::Task['tennis:scrape_all'].invoke
        }.to output(/🎾 Tennis scraping completed!/).to_stdout
      end
    end

    context 'when WTA scraping fails' do
      before do
        scraper = instance_double(TennisScraperService)
        allow(scraper).to receive_messages(scrape_wta_rankings: { success: false, error: 'WTA error' }, scrape_atp_rankings: { success: true, scraped_count: 150, saved_count: 140, last_updated: Time.current })
        allow(TennisScraperService).to receive(:new).and_return(scraper)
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
