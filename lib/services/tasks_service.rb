class Services::TasksService
  module Errors
    class TaskNotFound < StandardError; end
    class TagNotFound < StandardError; end
    class InvalidTaskQuery < StandardError; end
    class InvalidTaskCreation < StandardError; end
    class InvalidTaskUpdate < StandardError; end
    class InvalidTaskDestruction < StandardError; end
    class InvalidTag < StandardError; end
  end

  def initialize(
    tasks_repository:,
    time_now:
  )
    @_tasks_repository = tasks_repository
    @_time_now = time_now
  end

  def by_date_and_status(since_date:, until_date:, status:)
    query = Queries::ByDateAndStatus.new(
      since_date: since_date,
      until_date: until_date,
      status: status
    )

    query.validate!(
      Queries::ByDateAndStatus::Validators::DatesValidator.new,
      Queries::ByDateAndStatus::Validators::StatusValidator.new
    )
    unless query.errors.empty?
      raise Errors::InvalidTaskQuery, query.errors.join(", ")
    end

    @_tasks_repository.by_date_and_status(query)
  end

  def find(id)
    task, err = @_tasks_repository.find(id)

    case err
    when :task_not_found
      raise Errors::TaskNotFound, "task not found"
    else
      task
    end
  end

  def create(**params)
    new_task =
      Domain::Task.new(
        title: params["title"],
        description: params["description"],
        status: :created,
        tags: [],
        recurrence_settings:
          Domain::Task::RecurrenceSettings::Base.construct(
            **params["recurrence"].transform_keys(&:to_sym)
          )
      )
    new_task.validate!(
      Domain::Task::Validators::CreateValidator.new(@_time_now)
    )
    unless new_task.errors.empty?
      raise Errors::InvalidTaskCreation, new_task.errors.join(", ")
    end

    task, _ = @_tasks_repository.save(new_task)

    task
  end

  def update(
    **params
  )
    current_task_state, err = @_tasks_repository.find(params[:id])
    case err
    when :task_not_found
      raise Errors::TaskNotFound, "task not found"
    end

    updated_task =
      Domain::Task.new(
        id: params[:id],
        title: params["title"],
        description: params["description"],
        status: params["status"],
        tags: current_task_state.tags,
        recurrence_settings:
          Domain::Task::RecurrenceSettings::Base.construct(
            **params["recurrence"].transform_keys(&:to_sym)
          )
      )

    updated_task.validate!(
      Domain::Task::Validators::UpdateValidator.new(current_task_state)
    )
    unless updated_task.errors.empty?
      raise Errors::InvalidTaskUpdate, updated_task.errors.join(", ")
    end

    task, _ = @_tasks_repository.save(updated_task)

    task
  end

  def destroy(id:)
    task, err = @_tasks_repository.find(id)
    case err
    when :task_not_found
      raise Errors::TaskNotFound, "task not found"
    end

    task.validate!(
      Domain::Task::Validators::DestroyValidator.new
    )
    unless task.errors.empty?
      raise Errors::InvalidTaskDestruction, task.errors.join(", ")
    end

    task, _ = @_tasks_repository.destroy(id)

    task
  end

  def assign_tag(
    task_id:,
    tag_title:
  )
    tag = Domain::Tag.new(title: tag_title)
    tag.validate!(
      Domain::Tag::Validators::AssignmentValidator.new
    )
    unless tag.errors.empty?
      raise Errors::InvalidTag, tag.errors.join(", ")
    end

    task, err = @_tasks_repository.assign_tag(task_id, tag.title)
    case err
    when :task_not_found
      raise Errors::TaskNotFound, "task not found"
    else
      task
    end
  end

  def unassign_tag(
    task_id:,
    tag_title:
  )
    task, err = @_tasks_repository.unassign_tag(task_id, tag_title)
    case err
    when :task_not_found
      raise Errors::TaskNotFound, "task not found"
    when :tag_not_found
      raise Errors::TagNotFound, "tag not found"
    else
      task
    end
  end
end
