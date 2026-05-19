class Services::TasksService::Queries::ByDateAndStatus::Validators::DatesValidator
  def errors(query)
    errs = []

    if !query.since_date.nil? && Time.zone.parse(query.since_date).nil?
      errs << "invalid since_date"
    end
    if !query.until_date.nil? && Time.zone.parse(query.until_date).nil?
      errs << "invalid until_date"
    end

    if query.since_date && query.until_date && query.since_date >= query.until_date
      errs << "can't query by reversed interval"
    end

    errs
  end
end
