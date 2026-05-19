class Domain::Schedule::TaskInstance::Validators::PersistValidator
  STATE_TRANSITIONS = {
    created: %w[in_work canceled],
    in_work: %w[paused completed canceled],
    paused: %w[in_work canceled],
    completed: [],
    canceled: []
  }

  def initialize(previous_state:)
    @_previous_state = previous_state
  end

  def errors(task_instance)
    errs = []

    if !task_instance.is_in_default_state?
      previous_status = @_previous_state&.status&.to_sym || Domain::Schedule::TaskInstance::DEFAULT_STATUS

      if previous_status != task_instance.status.to_sym &&
        STATE_TRANSITIONS[previous_status].exclude?(task_instance.status)

        errs << "invalid status update"
      end
    end

    errs
  end
end
