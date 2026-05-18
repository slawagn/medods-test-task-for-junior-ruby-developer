class Schedule::TaskViewModel::RecurrenceSettings
  def initialize(recurrence_settings)
    @_recurrence_settings = recurrence_settings
  end

  def as_json
    common_fields =
      {
        type: @_recurrence_settings.type,
        time: @_recurrence_settings.time.strftime("%H:%M")
      }

    specific_fields =
      case @_recurrence_settings.type
      when :every_nth_day
        {
          n: @_recurrence_settings.n
        }
      when :monthly
        {
          day_of_month: @_recurrence_settings.day_of_month
        }
      when :on_date
        {
          dates: @_recurrence_settings.dates
        }
      when :on_odd_or_even_days
        {
          odd_or_even: @_recurrence_settings.odd_or_even
        }
      end

    common_fields.merge(specific_fields)
  end
end
