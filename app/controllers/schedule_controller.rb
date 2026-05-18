class ScheduleController < ApplicationController
  def initialize
    @_schedule_service =
      Services::ScheduleService.new(
        tasks_repository: TasksRepository.new
      )
  end

  def index
    schedule = @_schedule_service.by_dates(
      since_date: params[:since_date],
      until_date: params[:until_date]
    )

    render json: Schedule::ScheduleViewModel.new(
      tasks: schedule.tasks.map { |task| Schedule::TaskViewModel.new(task) },
      days: schedule.days.map { |day| Schedule::DayViewModel.new(day) }
    )
  rescue Services::ScheduleService::Errors::InvalidScheduleQuery => e
    render json: { errors: e }, status: :unprocessable_entity
  end
end
