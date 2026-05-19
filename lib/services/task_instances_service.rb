class Services::TaskInstancesService
  module Errors
    class TaskNotFound < StandardError; end
    class InvalidTaskInstanceUpdate < StandardError; end
  end

  def initialize(
    task_instances_repository:
  )
    @_task_instances_repository = task_instances_repository
  end

  def set_instance(
    task_id:,
    date:,
    status:
  )
    recorded_instance, err =
      @_task_instances_repository
        .find_by(task_id: task_id, date: date)
    case err
    when :task_not_found
      raise Errors::TaskNotFound, "task not found"
    when :no_instance_on_requested_date
      raise Errors::InvalidTaskInstanceUpdate, "no instance on requested date"
    end

    instance = recorded_instance.clone
    instance.status = status
    instance.validate!(
      Domain::Schedule::TaskInstance::Validators::PersistValidator.new(
        previous_state: recorded_instance
      )
    )
    unless instance.errors.empty?
      raise Errors::InvalidTaskInstanceUpdate, instance.errors.join(", ")
    end

    @_task_instances_repository.save(instance)
  end
end
