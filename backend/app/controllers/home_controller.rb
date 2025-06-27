class HomeController < ApplicationController
  def index
    @sports = Sport.all
    @players_count = Player.count
    @teams_count = Team.count
    @daily_records_count = DailyRecord.count
    @yearly_records_count = YearlyRecord.count

    render json: {
      sports: @sports.map { |sport| {
        id: sport.id,
        name: sport.name,
        code: sport.code,
        description: sport.description,
      }},
      statistics: {
        players_count: @players_count,
        teams_count: @teams_count,
        daily_records_count: @daily_records_count,
        yearly_records_count: @yearly_records_count,
      },
    }
  end
end
