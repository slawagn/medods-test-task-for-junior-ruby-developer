class Domain::Schedule::TaskInstance
  DEFAULT_STATUS = :created
  VALID_STATUSES = [
    :created,
    :in_work,
    :paused,
    :completed,
    :canceled
  ]

  attr_reader :task_id,
    :date,
    :status

  def initialize(
    task_id:,
    date:,
    status:
  )
    @task_id = task_id
    @date = date
    @status = status
  end
end
