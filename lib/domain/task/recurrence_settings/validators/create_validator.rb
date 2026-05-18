class Domain::Task::RecurrenceSettings::Validators::CreateValidator
  def initialize(time_now)
    @_time_now = time_now
  end

  def errors(settings)
    errs = []

    case settings.type
    when :every_nth_day
      if settings.n.nil? || settings.n < 1 || settings.n > 14
        errs << "invalid number of days between task repeats"
      end
    when :monthly
      if settings.day_of_month.nil? || settings.day_of_month < 1 || settings.day_of_month > 31
        errs << "invalid day of month for monthly task"
      end
    when :on_date
      if !settings.dates.present? || !settings.dates.is_a?(Array)
        errs << "invalid dates"

      else
        settings.dates.each do |date|
          if date < @_time_now
            errs << "invalid date"
            break
          end
        end
      end
    when :on_odd_or_even_days
      if %w[odd even].exclude?(settings.odd_or_even)
        errs << "invalid odd_or_even"
      end
    end

    errs
  end
end
