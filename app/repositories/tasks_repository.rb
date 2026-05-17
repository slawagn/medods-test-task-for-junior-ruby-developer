class TasksRepository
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

    db_tasks = db_tasks.order(scheduled_at: :asc)

    db_tasks.map { |db_task| from_db_task(db_task) }
  end

  def save(task)
    if task.id
      db_task = DbTask.find(task.id)
    end

    db_task ||= DbTask.new

    db_task.assign_attributes(
      title: task.title,
      description: task.description,
      scheduled_at: task.scheduled_at,
      status: task.status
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
      scheduled_at: db_task.scheduled_at,
      status: db_task.status.to_sym,
      tags: db_task.db_tags.map do |db_tag|
        Domain::Tag.new(
          id: db_tag.id,
          title: db_tag.title
        )
      end,
      recurrence_settings: recurrence_settings_factory(
        type: db_task.recurrence_type,
        time: db_task.scheduled_at,
        pattern: db_task.recurrence_pattern
      )
    )
  end

  def recurrence_settings_factory(type:, time:, pattern:)
    case type
    when :every_nth_day
      Domain::Task::RecurrenceSettings::DailyRecurrenceSettings.new(
        type: :every_nth_day,
        time: time,
        number_of_days: pattern.to_i
      )
    when :monthly
      Domain::Task::RecurrenceSettings::MonthlyRecurrenceSettings.new(
        type: :monthly,
        time: time,
        day_of_month: pattern.to_i
      )
    when :on_date
      date_strings = pattern.split(",")
      dates = date_strings.map do |ds|
        Date.new(
          *ds.split("-").map { |s| s.to_i }
        )
      end

      Domain::Task::RecurrenceSettings::OnDateRecurrenceSettings.new(
        type: :on_date,
        time: time,
        dates: dates
      )
    when :on_odd_or_even_days
      Domain::Task::RecurrenceSettings::OnOddOrEvenDaysRecurrenceSettings.new(
        type: :on_odd_or_even_days,
        time: time,
        odd_or_even:
          case pattern
          when "o"
            :odd
          when "e"
            :even
          end
      )
    end
  end
end
