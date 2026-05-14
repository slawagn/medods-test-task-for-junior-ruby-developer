class Services::TasksService
  module Errors
    class InvalidTaskQuery < StandardError; end
    class TaskNotFound < StandardError; end
    class InvalidTaskCreation < StandardError; end
    class InvalidTaskUpdate < StandardError; end
    class InvalidTaskDestruction < StandardError; end
  end

  def initialize(
    tasks_repository:,
    time_now:
  )
    @_tasks_repository = tasks_repository
    @_time_now = time_now
  end

  def by_date_and_status(since_date:, until_date:, status:)
    query = Services::Tasks::Queries::ByDateAndStatus.new(
      since_date: since_date,
      until_date: until_date,
      status: status
    )

    query.validate!(
      Services::Tasks::Queries::Validators::DatesValidator.new,
      Services::Tasks::Queries::Validators::StatusValidator.new
    )
    unless query.errors.empty?
      raise Errors::InvalidTaskQuery, query.errors.join(", ")
    end

    @_tasks_repository.by_date_and_status(query)
  end

  def find(id)
    @_tasks_repository.find(id) or raise Errors::TaskNotFound, "task not found"
  end

  def create(
    title:,
    description:,
    scheduled_at:
  )
    new_task =
      Domain::Task.new(
        title: title,
        description: description,
        scheduled_at: scheduled_at,
        status: :created
      )

    new_task.validate!(
      Domain::Task::Validators::CreateValidator.new(@_time_now)
    )
    unless new_task.errors.empty?
      raise Errors::InvalidTaskCreation, new_task.errors.join(", ")
    end

    @_tasks_repository.save(new_task)
  end

  def update(
    id:,
    title:,
    description:,
    scheduled_at:,
    status:
  )
    current_task_state = @_tasks_repository.find(id) or raise Errors::TaskNotFound, "task not found"

    updated_task =
      Domain::Task.new(
        id: id,
        title: title,
        description: description,
        scheduled_at: scheduled_at,
        status: status
      )

    updated_task.validate!(
      Domain::Task::Validators::UpdateValidator.new(current_task_state)
    )
    unless updated_task.errors.empty?
      raise Errors::InvalidTaskUpdate, updated_task.errors.join(", ")
    end

    @_tasks_repository.save(updated_task)
  end

  def destroy(id:)
    task = @_tasks_repository.find(id) or raise Errors::TaskNotFound, "task not found"

    task.validate!(
      Domain::Task::Validators::DestroyValidator.new
    )
    unless task.errors.empty?
      raise Errors::InvalidTaskDestruction, task.errors.join(", ")
    end

    @_tasks_repository.destroy(id)
  end
end
