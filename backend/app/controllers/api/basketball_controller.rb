class Api::BasketballController < ApplicationController
  def index
    # NBAとB.LEAGUEの選手データを取得
    players = Player.joins(:sport)
                   .where(sports: { code: [ 'NBA', 'B.LEAGUE' ] })
                   .includes(:sport)
                   .order(:name)

    teams = Team.joins(:sport)
               .where(sports: { code: [ 'NBA', 'B.LEAGUE' ] })
               .order(:name)

    yearly_records = YearlyRecord.joins(player: :sport)
                                .where(sports: { code: [ 'NBA', 'B.LEAGUE' ] })
                                .includes(:player, :team)
                                .order(year: :desc)

    daily_records = DailyRecord.joins(player: :sport)
                              .where(sports: { code: [ 'NBA', 'B.LEAGUE' ] })
                              .includes(:player, :team)
                              .order(game_date: :desc)

    render json: {
      players: players.map { |player| player_data(player) },
      teams: teams.map { |team| team_data(team) },
      yearly_records: yearly_records.map { |record| yearly_record_data(record) },
      daily_records: daily_records.map { |record| daily_record_data(record) },
    }
  end

  private

  def player_data(player)
    {
      id: player.id,
      name: player.name,
      position: player.position,
      birth_date: player.birth_date,
      height: player.height,
      weight: player.weight,
      sport_id: player.sport_id,
      player_identifier: player.player_identifier,
      sport: {
        id: player.sport.id,
        name: player.sport.name,
        code: player.sport.code,
        description: player.sport.description,
      },
      current_team: player.current_team ? {
        id: player.current_team.id,
        name: player.current_team.name,
        conference: player.current_team.conference,
        division: player.current_team.division,
      } : nil,
      related_players: player.related_players.map { |related| {
        id: related.id,
        name: related.name,
        position: related.position,
        sport: {
          id: related.sport.id,
          name: related.sport.name,
          code: related.sport.code,
        },
      }},
      cross_sport_career_stats: {},
    }
  end

  def team_data(team)
    {
      id: team.id,
      name: team.name,
      league: team.sport.code,
      conference: team.conference,
      division: team.division,
      sport_id: team.sport_id,
    }
  end

  def yearly_record_data(record)
    {
      id: record.id,
      player_id: record.player_id,
      team_id: record.team_id,
      sport_id: record.sport_id,
      year: record.year,
      games_played: record.games_played,
      stats: record.stats,
      notes: record.notes,
    }
  end

  def daily_record_data(record)
    {
      id: record.id,
      player_id: record.player_id,
      team_id: record.team_id,
      sport_id: record.sport_id,
      game_date: record.game_date,
      stats: record.stats,
      notes: record.notes,
    }
  end
end
