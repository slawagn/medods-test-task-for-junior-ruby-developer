class Tasks::TaskViewModel
  attr_reader :id,
    :title,
    :description,
    :scheduled_at,
    :status,
    :tags,
    :recurrence_settings

  def initialize(task)
    @id = task.id
    @title = task.title
    @description = task.description
    @scheduled_at = task.scheduled_at
    @status = task.status
    @tags = task.tags.map { |tag| TagViewModel.new(tag) }
    @recurrence_settings = RecurrenceSettings.new(task.recurrence_settings)
  end

  def as_json
    {
      "id": id,
      "title": title,
      "description": description,
      "scheduled_at": scheduled_at,
      "status": status,
      "tags": tags,
      "recurrence_settings": recurrence_settings
    }
  end
end
