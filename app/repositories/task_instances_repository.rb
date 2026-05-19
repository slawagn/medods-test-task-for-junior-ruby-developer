class TaskInstancesRepository
  def find_by(task_id:, date:)
    db_instance = DbTaskInstance.find_by(db_task_id: task_id, date: date)

    if db_instance
      return from_db_instance(db_instance), nil
    end

    db_task = DbTask.includes(:db_tags).find(task_id)
    task =
      Domain::Task.new(
        id: db_task.id,
        title: db_task.title,
        description: db_task.description,
        tags: db_task.db_tags.map do |db_tag|
          Domain::Tag.new(
            id: db_tag.id,
            title: db_tag.title
          )
        end,
        date_span:
          Domain::Task::DateSpan.new(
            since: db_task.spans_since,
            upto: db_task.spans_upto
          ),
        recurrence_settings: recurrence_settings_factory(
          type: db_task.recurrence_type,
          time: db_task.scheduled_at,
          pattern: db_task.recurrence_pattern
        )
      )

    if task.is_on_day?(date)
      return Domain::Schedule::TaskInstance.construct_default(
          task_id: task_id,
          date: date
        ),
        nil
    end

    return nil, :no_instance_on_requested_date
  rescue ActiveRecord::RecordNotFound
    return nil, :task_not_found
  end

  def save(task_instance)
    db_task_instance =
      DbTaskInstance.find_by(id: task_instance.id)

    db_task_instance ||= DbTaskInstance.new

    db_task_instance.assign_attributes(
      db_task_id: task_instance.task_id,
      date: task_instance.date,
      status: task_instance.status
    )

    db_task_instance.save!

    from_db_instance(db_task_instance)
  end

  private

  def from_db_instance(db_instance)
    Domain::Schedule::TaskInstance.new(
      id: db_instance.id,
      task_id: db_instance.db_task_id,
      date: db_instance.date,
      status: db_instance.status
    )
  end

  def recurrence_settings_factory(type:, time:, pattern:)
    conditional_argument =
      case type
      when "every_nth_day"
        { n: pattern.to_i }
      when "monthly"
        { day_of_month: pattern.to_i }
      when "on_date"
        date_strings = pattern.split(",")
        dates = date_strings

        { dates: dates }
      when "on_odd_or_even_days"
        {
          odd_or_even:
            case pattern
            when "o"
              :odd
            when "e"
              :even
            end
        }
      end

    Domain::Task::RecurrenceSettings::Base.construct(
      type: type,
      time: time,
      **conditional_argument
    )
  end
end
