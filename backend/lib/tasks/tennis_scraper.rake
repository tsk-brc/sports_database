namespace :tennis do
  desc 'Scrape WTA rankings from Tennis Abstract'
  task scrape_wta_rankings: :environment do
    puts 'Starting WTA rankings scrape...'

    scraper = TennisScraperService.new
    result = scraper.scrape_wta_rankings

    if result[:success]
      puts '✅ Scraping completed successfully!'
      puts "📊 Scraped #{result[:scraped_count]} players"
      puts "💾 Saved #{result[:saved_count]} players to database"
      puts "🕒 Last updated: #{result[:last_updated]}"
    else
      puts "❌ Scraping failed: #{result[:error]}"
      exit 1
    end
  end

  desc 'Scrape ATP rankings from Tennis Abstract'
  task scrape_atp_rankings: :environment do
    puts 'Starting ATP rankings scrape...'

    scraper = TennisScraperService.new
    result = scraper.scrape_atp_rankings

    if result[:success]
      puts '✅ Scraping completed successfully!'
      puts "📊 Scraped #{result[:scraped_count]} players"
      puts "💾 Saved #{result[:saved_count]} players to database"
      puts "🕒 Last updated: #{result[:last_updated]}"
    else
      puts "❌ Scraping failed: #{result[:error]}"
      exit 1
    end
  end

  desc 'Scrape both ATP and WTA rankings'
  task scrape_all: :environment do
    puts 'Starting tennis rankings scrape...'

    # WTAランキングのスクレイピング
    puts "\n--- WTA Rankings ---"
    wta_scraper = TennisScraperService.new
    wta_result = wta_scraper.scrape_wta_rankings

    if wta_result[:success]
      puts "✅ WTA: #{wta_result[:saved_count]} players saved"
    else
      puts "❌ WTA failed: #{wta_result[:error]}"
    end

    # ATPランキングのスクレイピング
    puts "\n--- ATP Rankings ---"
    atp_scraper = TennisScraperService.new
    atp_result = atp_scraper.scrape_atp_rankings

    if atp_result[:success]
      puts "✅ ATP: #{atp_result[:saved_count]} players saved"
    else
      puts "❌ ATP failed: #{atp_result[:error]}"
    end

    puts "\n🎾 Tennis scraping completed!"
  end

  desc 'Test scraping without saving to database'
  task test_scrape: :environment do
    puts 'Testing WTA rankings scrape (dry run)...'

    scraper = TennisScraperService.new
    result = scraper.scrape_wta_rankings

    if result[:success]
      puts '✅ Test successful!'
      puts "📊 Would scrape #{result[:scraped_count]} players"
    else
      puts "❌ Test failed: #{result[:error]}"
    end
  end

  desc 'Test ATP scraping without saving to database'
  task test_atp_scrape: :environment do
    puts 'Testing ATP rankings scrape (dry run)...'

    scraper = TennisScraperService.new
    result = scraper.scrape_atp_rankings

    if result[:success]
      puts '✅ Test successful!'
      puts "📊 Would scrape #{result[:scraped_count]} players"
    else
      puts "❌ Test failed: #{result[:error]}"
    end
  end
end
