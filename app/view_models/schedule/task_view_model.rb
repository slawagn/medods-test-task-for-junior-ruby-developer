class Schedule::TaskViewModel
  attr_reader :id,
    :title,
    :description,
    :status,
    :tags,
    :date_span,
    :recurrence_settings

  def initialize(task)
    @id = task.id
    @title = task.title
    @description = task.description
    @status = task.status
    @tags = task.tags.map { |tag| TagViewModel.new(tag) }
    @date_span = DateSpan.new(task.date_span)
    @recurrence_settings = RecurrenceSettings.new(task.recurrence_settings)
  end

  def as_json
    {
      "id": id,
      "title": title,
      "description": description,
      "status": status,
      "tags": tags,
      "date_span": date_span,
      "recurrence_settings": recurrence_settings
    }
  end
end
