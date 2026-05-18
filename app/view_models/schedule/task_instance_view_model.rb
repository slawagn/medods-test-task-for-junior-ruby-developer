class Schedule::TaskInstanceViewModel
  attr_reader :task_id,
    :status

  def initialize(
    task_id:,
    status:
  )
    @task_id = task_id
    @status = status
  end

  def as_json
    {
      task_id: task_id,
      status: status
    }
  end
end
