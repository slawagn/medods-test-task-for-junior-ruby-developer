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
    :scheduled_at,
    :status,
    :tags,
    :recurrence_settings

  def initialize(
    id: nil,
    title:,
    description:,
    scheduled_at:,
    status:,
    tags:,
    recurrence_settings:
  )
    @id = id
    @title = title
    @description = description
    @scheduled_at = scheduled_at
    @status = status
    @tags = tags
    @recurrence_settings = recurrence_settings
  end
end
