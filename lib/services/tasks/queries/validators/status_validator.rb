class Services::Tasks::Queries::Validators::StatusValidator
  def errors(query)
    errs = []

    unless query.status.nil? || Domain::Task::VALID_STATUSES.include?(query.status)
      errs << "invalid status: #{query.status}"
    end

    errs
  end
end
