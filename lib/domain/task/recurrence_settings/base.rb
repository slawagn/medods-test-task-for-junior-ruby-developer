class Domain::Task::RecurrenceSettings::Base
  attr_reader :type,
    :time

  def initialize(
    type:,
    time:
  )
    @type = type
    @time = time
  end
end
