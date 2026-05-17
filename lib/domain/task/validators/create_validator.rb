class Domain::Task::Validators::CreateValidator
  def initialize(time_now)
    @_time_now = time_now
  end

  def errors(task)
    errs = []

    # if task.scheduled_at.nil?
    #   errs << "invaid schedule date"
    # elsif task.scheduled_at < @_time_now
    #   errs << "can't create a task in the past"
    # end

    errs
  end
end
