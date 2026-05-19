class Services::TaskInstancesService
  module Errors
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
    recorded_instance =
      @_task_instances_repository
        .find_by(task_id: task_id, date: date)

    instance =
      case recorded_instance
      when nil
        Domain::Schedule::TaskInstance.construct_default(
          task_id: task_id,
          date: date
        )
      else
        i = recorded_instance.clone
        i.status = status
        i
      end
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
