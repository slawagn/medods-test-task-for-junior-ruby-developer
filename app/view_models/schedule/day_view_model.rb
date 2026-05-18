class Schedule::DayViewModel
  attr_reader :date,
    :task_ids

  def initialize(day)
    @date = day.date
    @task_ids = day.tasks.map(&:id)
  end

  def as_json
  {
    date: date,
    task_ids: task_ids
  }
  end
end
