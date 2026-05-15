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
    :tags

  def initialize(
    id: nil,
    title:,
    description:,
    scheduled_at:,
    status:,
    tags: []
  )
    @id = id
    @title = title
    @description = description
    @scheduled_at = scheduled_at
    @status = status
    @tags = tags
  end
end
