class Domain::Task::Validators::UpdateValidator
  STATE_TRANSITIONS = {
    created: %i[in_work canceled],
    in_work: %i[paused completed canceled],
    paused: %i[in_work canceled],
    completed: [],
    canceled: []
  }

  def initialize(previous_state)
    @_previous_state = previous_state
  end

  def errors(task)
    errs = []

    unless STATE_TRANSITIONS[@_previous_state.status].include?(task.status)
      errs << "invalid status update: #{@_previous_state.status} -> #{task.status}"
    end

    errs
  end
end
