class TaskInstances::TaskInstanceViewModel
  attr_reader :task_id,
    :date,
    :status

  def initialize(task_instance)
    @task_id = task_instance.task_id
    @date = task_instance.date
    @status = task_instance.status
  end

  def as_json
    {
      task_id: task_id,
      date: date,
      status: status
    }
  end
end
