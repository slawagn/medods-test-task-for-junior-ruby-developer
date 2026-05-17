class Domain::Task::RecurrenceSettings::OnDateRecurrenceSettings < Domain::Task::RecurrenceSettings::Base
  attr_reader :dates

  def initialize(
    type:,
    time:,
    dates:
  )
    super(type: type, time: time)

    @dates = dates
  end
end
