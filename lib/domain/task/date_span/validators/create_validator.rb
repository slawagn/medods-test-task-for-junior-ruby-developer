class Domain::Task::DateSpan::Validators::CreateValidator
  def initialize(time_now)
    @_time_now = time_now
  end

  def errors(date_span)
    errs = []

    if date_span.since >= date_span.upto
      errs << "can't have start of a date span later than its end"
    end

    if date_span.since < @_time_now
      errs << "can't schedule in the past"
    end

    errs
  end
end
