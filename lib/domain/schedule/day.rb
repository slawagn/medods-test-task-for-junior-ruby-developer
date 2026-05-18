class Domain::Schedule::Day
  attr_reader :date,
    :task_instances

  def initialize(
    date:,
    task_instances:
  )
    @date = date
    @task_instances = task_instances
  end
end
