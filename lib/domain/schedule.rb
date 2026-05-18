class Domain::Schedule
  def initialize(tasks:, since:, upto:)
    @_tasks = tasks
    @_since = since
    @_upto = upto
  end

  def days
    @days ||=
      (@_since...@_upto)
        .map do |date|
          tasks = @_tasks.filter { |task| task.is_on_day?(date) }

          if tasks.empty?
            nil
          else
            Day.new(
              date: date,
              tasks: tasks
            )
          end
        end
        .compact
  end

  def tasks
    @tasks ||=
      days
        .map(&:tasks)
        .flatten
        .uniq(&:id)
        .sort_by(&:id)
  end
end
