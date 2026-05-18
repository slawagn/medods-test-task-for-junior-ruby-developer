class Domain::Task::RecurrenceSettings::DailyRecurrenceSettings < Domain::Task::RecurrenceSettings::Base
  attr_reader :n

  def initialize(
    type:,
    time:,
    number_of_days:
  )
    super(type: type, time: time)

    @n = number_of_days.to_i
  end
end
