class Api::TennisScraperController < ApplicationController
  before_action :authenticate_admin, only: [ :scrape_wta_rankings, :scrape_atp_rankings ]

  def scrape_wta_rankings
    begin
      scraper = TennisScraperService.new
      result = scraper.scrape_wta_rankings

      if result[:success]
        render json: {
          success: true,
          message: 'WTA rankings scraped successfully',
          data: {
            scraped_count: result[:scraped_count],
            saved_count: result[:saved_count],
            last_updated: result[:last_updated],
          },
        }
      else
        render json: {
          success: false,
          error: result[:error],
        }, status: :unprocessable_content
      end

    rescue StandardError => e
      Rails.logger.error "Tennis scraper error: #{e.message}"
      render json: {
        success: false,
        error: "Internal server error: #{e.message}",
      }, status: :internal_server_error
    end
  end

  def scrape_atp_rankings
    begin
      scraper = TennisScraperService.new
      result = scraper.scrape_atp_rankings

      if result[:success]
        render json: {
          success: true,
          message: 'ATP rankings scraped successfully',
          data: {
            scraped_count: result[:scraped_count],
            saved_count: result[:saved_count],
            last_updated: result[:last_updated],
          },
        }
      else
        render json: {
          success: false,
          error: result[:error],
        }, status: :unprocessable_content
      end

    rescue StandardError => e
      Rails.logger.error "Tennis scraper error: #{e.message}"
      render json: {
        success: false,
        error: "Internal server error: #{e.message}",
      }, status: :internal_server_error
    end
  end

  def scrape_status
    # 最新のスクレイピング状況を確認
    wta_sport = Sport.find_by(code: 'WTA')
    atp_sport = Sport.find_by(code: 'ATP')

    status_data = {}

    if wta_sport
      latest_wta_player = wta_sport.players.order(updated_at: :desc).first
      latest_wta_record = wta_sport.yearly_records.order(updated_at: :desc).first

      status_data[:wta] = {
        total_players: wta_sport.players.count,
        latest_player_update: latest_wta_player&.updated_at,
        latest_record_update: latest_wta_record&.updated_at,
        has_ranking_data: latest_wta_record&.stats&.key?('wta_ranking'),
      }
    end

    if atp_sport
      latest_atp_player = atp_sport.players.order(updated_at: :desc).first
      latest_atp_record = atp_sport.yearly_records.order(updated_at: :desc).first

      status_data[:atp] = {
        total_players: atp_sport.players.count,
        latest_player_update: latest_atp_player&.updated_at,
        latest_record_update: latest_atp_record&.updated_at,
        has_ranking_data: latest_atp_record&.stats&.key?('atp_ranking'),
      }
    end

    if status_data.empty?
      render json: {
        success: false,
        error: 'No tennis sports found',
      }, status: :not_found
    else
      render json: {
        success: true,
        data: status_data,
      }
    end
  end

  private

  def authenticate_admin
    # 簡易的な認証（実際の実装では適切な認証システムを使用）
    # 開発環境では無効化
    return if Rails.env.development?

    # 本番環境では適切な認証を実装
    # 例: API key, JWT token, など
    render json: { error: 'Unauthorized' }, status: :unauthorized
  end
end
