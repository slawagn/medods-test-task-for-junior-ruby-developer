class Domain::Task::Validators::UpdateValidator
  STATE_TRANSITIONS = {
    created: %w[in_work canceled],
    in_work: %w[paused completed canceled],
    paused: %w[in_work canceled],
    completed: [],
    canceled: []
  }

  def initialize(previous_state)
    @_previous_state = previous_state
  end

  def errors(task)
    errs = []

    if @_previous_state.status != task.status && !STATE_TRANSITIONS[@_previous_state.status].include?(task.status)
      errs << "invalid status update"
    end

    errs
  end
end
