class Tasks::TaskViewModel
  attr_reader :id,
    :title,
    :description,
    :status,
    :tags,
    :recurrence_settings

  def initialize(task)
    @id = task.id
    @title = task.title
    @description = task.description
    @status = task.status
    @tags = task.tags.map { |tag| TagViewModel.new(tag) }
    @recurrence_settings = RecurrenceSettings.new(task.recurrence_settings)
  end

  def as_json
    {
      "id": id,
      "title": title,
      "description": description,
      "status": status,
      "tags": tags,
      "recurrence_settings": recurrence_settings
    }
  end
end
