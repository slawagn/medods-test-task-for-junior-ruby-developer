class Domain::Task::RecurrenceSettings::MonthlyRecurrenceSettings < Domain::Task::RecurrenceSettings::Base
  attr_reader :day_of_month

  def initialize(
    type:,
    time:,
    day_of_month:
  )
    super(type: type, time: time)

    @day_of_month = day_of_month.to_i
  end
end
