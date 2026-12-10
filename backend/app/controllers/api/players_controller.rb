class Api::PlayersController < ApplicationController
  def index
    players = Player.includes(:sport, :teams, :player_teams, :yearly_records, :daily_records).order(:name)
    players_data = players.map do |player|
      player_data = player.as_json(include: [ :sport ])
      player_data['current_team'] = player.current_team&.as_json
      player_data['related_players'] = player.related_players.as_json(include: [ :sport ])
      player_data['cross_sport_career_stats'] = player.cross_sport_career_stats
      player_data
    end
    render json: players_data
  end
  def show
    player = Player.includes(:sport, :teams, :player_teams, :yearly_records, :daily_records)
                   .find(params.expect(:id))

    player_data = player.as_json(include: [ :sport ])
    player_data['current_team'] = player.current_team&.as_json
    player_data['related_players'] = player.related_players.as_json(include: [ :sport ])
    player_data['cross_sport_career_stats'] = player.cross_sport_career_stats

    render json: player_data
  end

  def related
    players = Player.where(player_identifier: params[:identifier])
                   .includes(:sport, :teams, :player_teams, :yearly_records, :daily_records)
                   .order(:name)

    players_data = players.map do |player|
      player_data = player.as_json(include: [ :sport ])
      player_data['current_team'] = player.current_team&.as_json
      player_data['cross_sport_career_stats'] = player.cross_sport_career_stats
      player_data
    end

    render json: players_data
  end
end
