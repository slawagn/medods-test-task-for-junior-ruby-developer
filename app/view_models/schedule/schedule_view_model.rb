class Schedule::ScheduleViewModel
  attr_reader :tasks,
    :days

  def initialize(
    tasks:,
    days:
  )
    @tasks = tasks
    @days = days
  end

  def as_json
    {
      tasks: tasks,
      days: days
    }
  end
end
