class Services::ScheduleService
  module Errors
    class InvalidScheduleQuery < StandardError; end
  end

  def initialize(tasks_repository:)
    @_tasks_repository = tasks_repository
  end

  def by_dates(
    since_date:,
    until_date:
  )
    query = Queries::ByDate.new(
      since_date: since_date,
      until_date: until_date
    )
    query.validate!(
      Queries::ByDate::Validators::DatesValidator.new
    )
    unless query.errors.empty?
      raise Errors::InvalidScheduleQuery, query.errors.join(", ")
    end

    @_tasks_repository.get_schedule_by_date(query)
  end
end
