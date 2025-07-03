require 'nokogiri'
require 'open-uri'
require 'net/http'

class TennisScraperService
  WTA_RANKINGS_URL = 'https://tennisabstract.com/reports/wtaRankings.html'
  ATP_RANKINGS_URL = 'https://tennisabstract.com/reports/atpRankings.html'

  def initialize
    @logger = Rails.logger
  end

  def scrape_wta_rankings
    begin
      @logger.info "Starting WTA rankings scrape from #{WTA_RANKINGS_URL}"

      # ページの取得
      doc = fetch_page(WTA_RANKINGS_URL)
      return { success: false, error: 'Failed to fetch page' } unless doc

      # ランキングデータの抽出
      rankings = extract_rankings(doc)

      # データベースへの保存
      saved_count = save_rankings_to_database(rankings, 'WTA')

      {
        success: true,
        scraped_count: rankings.length,
        saved_count: saved_count,
        last_updated: Time.current,
      }

    rescue StandardError => e
      @logger.error "Error scraping WTA rankings: #{e.message}"
      { success: false, error: e.message }
    end
  end

  def scrape_atp_rankings
    begin
      @logger.info "Starting ATP rankings scrape from #{ATP_RANKINGS_URL}"

      # ページの取得
      doc = fetch_page(ATP_RANKINGS_URL)
      return { success: false, error: 'Failed to fetch page' } unless doc

      # ランキングデータの抽出
      rankings = extract_rankings(doc)

      # データベースへの保存
      saved_count = save_rankings_to_database(rankings, 'ATP')

      {
        success: true,
        scraped_count: rankings.length,
        saved_count: saved_count,
        last_updated: Time.current,
      }

    rescue StandardError => e
      @logger.error "Error scraping ATP rankings: #{e.message}"
      { success: false, error: e.message }
    end
  end

  private

  def fetch_page(url)
    uri = URI(url)
    response = Net::HTTP.get_response(uri)

    if response.is_a?(Net::HTTPSuccess)
      Nokogiri::HTML(response.body)
    else
      @logger.error "HTTP request failed: #{response.code} #{response.message}"
      nil
    end
  rescue StandardError => e
    @logger.error "Error fetching page: #{e.message}"
    nil
  end

  def extract_rankings(doc)
    rankings = []

    # テーブルからランキングデータを抽出
    doc.css('table tr').each do |row|
      cells = row.css('td')
      next if cells.empty? || cells.length < 4

      begin
        # ランキング、選手名、国、生年月日を抽出
        rank_text = cells[0]&.text&.strip
        next unless rank_text&.match?(/^\d+$/)

        rank = rank_text.to_i
        player_link = cells[1]&.css('a')&.first
        player_name = player_link&.text&.strip
        country = cells[2]&.text&.strip
        birthdate_text = cells[3]&.text&.strip

        next unless player_name && country && birthdate_text

        # 生年月日のパース
        birthdate = parse_birthdate(birthdate_text)
        next unless birthdate

        rankings << {
          rank: rank,
          name: player_name,
          country: country,
          birth_date: birthdate,
          player_identifier: generate_player_identifier(player_name, country),
        }

      rescue StandardError => e
        @logger.warn "Error parsing row: #{e.message}"
        next
      end
    end

    rankings
  end

  def parse_birthdate(date_text)
    Date.parse(date_text)
  rescue ArgumentError
    @logger.warn "Invalid date format: #{date_text}"
    nil
  end

  def generate_player_identifier(name, country)
    # 選手識別子の生成（名前と国の組み合わせ）
    "#{name.downcase.gsub(/\s+/, '-')}-#{country.downcase}"
  end

  def save_rankings_to_database(rankings, sport_code)
    sport = Sport.find_by(code: sport_code)
    return 0 unless sport

    saved_count = 0

    rankings.each do |ranking_data|
      begin
        # 既存の選手を検索または新規作成
        player = Player.find_or_initialize_by(
          player_identifier: ranking_data[:player_identifier],
          sport: sport
        )

        # 選手情報の更新
        player.assign_attributes(
          name: ranking_data[:name],
          position: 'Singles',
          birth_date: ranking_data[:birth_date]
        )

        if player.save
          saved_count += 1

          # テニス用のチームを取得（WTA Tour または ATP Tour）
          team = sport.teams.first
          if team
            # PlayerTeamの関連付けを作成
            create_player_team_association(player, team)

            # ランキング情報をstatsとして保存
            update_player_ranking(player, ranking_data[:rank])
          else
            @logger.warn "No team found for #{sport_code} sport, skipping team association for player #{ranking_data[:name]}"
          end
        else
          @logger.warn "Failed to save player #{ranking_data[:name]}: #{player.errors.full_messages}"
        end

      rescue StandardError => e
        @logger.error "Error saving player #{ranking_data[:name]}: #{e.message}"
      end
    end

    saved_count
  end

  def update_player_ranking(player, rank)
    # 現在の年の記録を取得または作成
    current_year = Time.current.year

    # テニス用のチームを取得（WTA Tour または ATP Tour）
    team = player.sport.teams.first
    return false unless team

    yearly_record = YearlyRecord.find_or_initialize_by(
      player: player,
      team: team,
      sport: player.sport,
      year: current_year
    )

    # ランキング情報をstatsに追加
    stats = yearly_record.stats || {}
    if player.sport.code == 'WTA'
      stats['wta_ranking'] = rank
    elsif player.sport.code == 'ATP'
      stats['atp_ranking'] = rank
    end
    stats['ranking_date'] = Time.current.to_date.to_s

    yearly_record.assign_attributes(
      stats: stats,
      games_played: stats['matches_played'] || 0
    )

    yearly_record.save!
  end

  def create_player_team_association(player, team)
    # 既存の関連付けがない場合のみ作成
    unless PlayerTeam.exists?(player: player, team: team)
      PlayerTeam.create!(
        player: player,
        team: team,
        start_date: Time.current.beginning_of_year,
        end_date: nil
      )
    end
  end
end
