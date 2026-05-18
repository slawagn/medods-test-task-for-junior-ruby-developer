class Schedule::ScheduleViewModel
  attr_reader :tasks,
    :days

  def initialize(schedule)
    @tasks = schedule.tasks.map { |task| Schedule::TaskViewModel.new(task) }
    @days = schedule.days.map { |day| Schedule::DayViewModel.new(day) }
  end

  def as_json
    {
      tasks: tasks,
      days: days
    }
  end
end
