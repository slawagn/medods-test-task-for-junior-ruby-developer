class Domain::Task::Validators::DestroyValidator
  def errors(task)
    errs = []

    if task.status != :canceled
      errs << "can't delete a task with status other than 'canceled'"
    end

    errs
  end
end
