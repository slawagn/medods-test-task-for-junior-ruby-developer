class Domain::Task::DateSpan::Validators::UpdateValidator
  def initialize(time_now, previous_state)
    @_time_now = time_now
    @_previous_state = previous_state
  end

  def errors(date_span)
    errs = []

    if date_span.since >= date_span.upto
      errs << "can't have start of a date span later than its end"
    end

    if date_span.since < @_time_now
      errs << "can't schedule in the past"
    end

    if @_previous_state.since < date_span.since || @_previous_state.upto > date_span.upto
      errs << "can only extend datespan"
    end

    errs
  end
end
