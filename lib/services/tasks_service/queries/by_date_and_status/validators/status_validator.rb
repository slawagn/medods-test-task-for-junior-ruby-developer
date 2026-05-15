class Services::TasksService::Queries::ByDateAndStatus::Validators::StatusValidator
  def errors(query)
    errs = []

    unless query.status.nil? || Domain::Task::VALID_STATUSES.include?(query.status)
      errs << "invalid status"
    end

    errs
  end
end
