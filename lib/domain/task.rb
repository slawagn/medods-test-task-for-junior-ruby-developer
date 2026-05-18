class Domain::Task
  include Mixins::Validatable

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
    :status,
    :tags,
    :date_span,
    :recurrence_settings

  def initialize(
    id: nil,
    title:,
    description:,
    status:,
    tags:,
    date_span:,
    recurrence_settings:
  )
    @id = id
    @title = title
    @description = description
    @status = status
    @tags = tags
    @date_span = date_span
    @recurrence_settings = recurrence_settings
  end

  def validate!(
    *task_validators,
    recurrence_settings_validators:,
    date_span_validators:
  )
    super(*task_validators)

    recurrence_settings.validate!(*recurrence_settings_validators)
    date_span.validate!(*date_span_validators)

    @errors += recurrence_settings.errors + date_span.errors
  end
end
