class TasksRepository
  def get_schedule_by_date(query)
    db_tasks =
      DbTask
        .includes(:db_tags)
        .where("spans_since < ?", query.until_date)
        .where("spans_upto > ?", query.since_date)
        .order(spans_since: :asc)

    db_task_instances =
      DbTaskInstance
        .where(db_task: db_tasks)
        .where("date >= ?", query.since_date)
        .where("date < ?", query.until_date)

    Domain::Schedule.new(
      tasks:
        db_tasks.map { |db_task| from_db_task(db_task) },
      persisted_instances:
        db_task_instances
          .map { |instance| from_db_instance(instance) },
      since: date_from_string(query.since_date),
      upto: date_from_string(query.until_date)
    )
  end

  def find(id)
    db_task = DbTask.find(id)

    return from_db_task(db_task), nil
  rescue ActiveRecord::RecordNotFound
    return nil, :task_not_found
  end

  def by_date_and_status(query)
    db_tasks = DbTask.includes(:db_tags).all

    db_tasks = db_tasks.where("scheduled_at >= ?", query.since_date) unless query.since_date.nil?
    db_tasks = db_tasks.where("scheduled_at < ?", query.until_date) unless query.until_date.nil?
    db_tasks = db_tasks.where(status: query.status) unless query.status.nil?

    db_tasks = db_tasks.order(spans_since: :asc)

    db_tasks.map { |db_task| from_db_task(db_task) }
  end

  def save(task)
    db_task =
      if task.id
        DbTask.find(task.id)
      end

    db_task ||= DbTask.new

    db_task.assign_attributes(
      title: task.title,
      description: task.description,
      recurrence_type: task.recurrence_settings.type,
      recurrence_pattern: pattern_from_recurrence_settings(task.recurrence_settings),
      scheduled_at: task.recurrence_settings.time,
      spans_since: task.date_span.since,
      spans_upto: task.date_span.upto
    )
    db_task.save!

    return from_db_task(db_task), nil
  rescue ActiveRecord::RecordNotFound
    return nil, :task_not_found
  end

  def destroy(id)
    db_task = DbTask.find(id)
    db_task.destroy!

    return from_db_task(db_task), nil
  rescue ActiveRecord::RecordNotFound
    return nil, :task_not_found
  rescue ActiveRecord::DeleteRestrictionError
    return nil, :cant_delete_task_with_existing_instances
  end

  def assign_tag(task_id, tag_title)
    db_task = DbTask.find(task_id)
    db_tag = DbTag.find_or_create_by!(title: tag_title)

    unless db_task.db_tags.include?(db_tag)
      db_task.db_tags << db_tag
    end

    return from_db_task(db_task), nil
  rescue ActiveRecord::RecordNotFound
    return nil, :task_not_found
  end

  def unassign_tag(task_id, tag_title)
    db_task = DbTask.find(task_id)
    db_tag = db_task.db_tags.find_by(title: tag_title)

    unless db_task.db_tags.include?(db_tag)
      return nil, :tag_not_found
    end

    db_task.db_tags.delete(db_tag)

    return from_db_task(db_task), nil
  rescue ActiveRecord::RecordNotFound
    return nil, :task_not_found
  end

  private

  def from_db_task(db_task)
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
  end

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

  def pattern_from_recurrence_settings(settings)
      case settings.type
      when :every_nth_day
        settings.n.to_s
      when :monthly
        settings.day_of_month.to_s
      when :on_date
        settings.dates.join(",")
      when :on_odd_or_even_days
        case settings.odd_or_even
        when :odd
          "o"
        when :even
          "e"
        end
      end
  end

  def date_from_string(s)
    Date.new(*s.split("-").map(&:to_i))
  end
end
