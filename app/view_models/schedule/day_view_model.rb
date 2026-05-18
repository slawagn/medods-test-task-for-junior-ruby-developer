class Schedule::DayViewModel
  attr_reader :date,
    :task_instances

  def initialize(day)
    @date = day.date
    @task_instances =
      day.task_instances.map do |instance|
        Schedule::TaskInstanceViewModel.new(
          task_id: instance.task_id,
          status: instance.status
        )
      end
  end

  def as_json
  {
    date: date,
    task_instances: task_instances
  }
  end
end
