class Domain::Schedule
  def initialize(
    tasks:,
    persisted_instances:,
    since:,
    upto:
  )
    @_tasks = tasks
    @_persisted_instances = persisted_instances
    @_since = since
    @_upto = upto
  end

  def days
    h = default_instances
    overrides.each do |date, instance_hash|
      instance_hash.each do |task_id, instance|
        h[date] ||= {}
        h[date][task_id] = instance
      end
    end

    h
      .reject { |date, instance_hash| instance_hash.empty? }
      .map do |date, instance_hash|
        Day.new(
          date: date,
          task_instances:
            instance_hash.map do |task_id, instance|
              instance
            end
        )
      end
  end

  def tasks
    @_task_ids ||= days.map(&:task_instances).flatten.map(&:task_id)
    @tasks ||=
      @_tasks.filter do |task|
        @_task_ids.include?(task.id)
      end
  end

  private

  def default_instances
    (@_since...@_upto)
      .to_h do |date|
        tasks_at_date = @_tasks.filter { |task| task.is_on_day?(date) }
        h = tasks_at_date.to_h do |task|
          [ task.id, TaskInstance.new(task_id: task.id, date: date, status: TaskInstance::DEFAULT_STATUS) ]
        end

        [ date, h ]
      end
  end

  def overrides
    @_persisted_instances.to_h do |instance|
      [ instance.date, { instance.task_id => instance } ]
    end
  end
end
