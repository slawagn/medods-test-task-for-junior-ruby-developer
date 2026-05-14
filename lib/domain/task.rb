class Domain::Task
  VALID_STATUSES = [
    :created,
    :in_work,
    :paused,
    :completed,
    :canceled
  ]

  attr_reader :id,
    :title,
    :description,
    :scheduled_at,
    :status,
    :errors

  def initialize(
    id: nil,
    title:,
    description:,
    scheduled_at:,
    status:
  )
    @id = id
    @title = title
    @description = description
    @scheduled_at = scheduled_at
    @status = status

    @errors = {}
  end

  def validate!(*validators)
    @errors =
      validators
        .map { |validator| validator.errors(self) }
        .flatten
        .compact
  end
end
