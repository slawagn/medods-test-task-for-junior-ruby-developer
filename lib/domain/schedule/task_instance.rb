class Domain::Schedule::TaskInstance
  include Mixins::Validatable

  def self.construct_default(
    task_id:,
    date:
  )
    new(
      id: nil,
      task_id: task_id,
      date: date,
      status: DEFAULT_STATUS
    )
  end

  DEFAULT_STATUS = :created
  VALID_STATUSES = [
    :created,
    :in_work,
    :paused,
    :completed,
    :canceled
  ]

  attr_reader :id,
    :task_id,
    :date
  attr_accessor :status

  def initialize(
    id:,
    task_id:,
    date:,
    status:
  )
    @id = id
    @task_id = task_id
    @date = date
    @status = status
  end

  def is_in_default_state?
    status == DEFAULT_STATUS
  end
end
