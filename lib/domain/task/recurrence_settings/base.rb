class Domain::Task::RecurrenceSettings::Base
  include Mixins::Validatable

  def self.construct(
    type:,
    time:,
    **conditional_params
  )
    case type
    when "every_nth_day"
      Domain::Task::RecurrenceSettings::DailyRecurrenceSettings.new(
        type: :every_nth_day,
        time: time,
        number_of_days: conditional_params[:n].to_i
      )
    when "monthly"
      Domain::Task::RecurrenceSettings::MonthlyRecurrenceSettings.new(
        type: :monthly,
        time: time,
        day_of_month: conditional_params[:day_of_month].to_i
      )
    when "on_date"
      Domain::Task::RecurrenceSettings::OnDateRecurrenceSettings.new(
        type: :on_date,
        time: time,
        dates:
          conditional_params[:dates].map do |str|
            Date.new(*str.split("-").map(&:to_i))
          end
      )
    when "on_odd_or_even_days"
      Domain::Task::RecurrenceSettings::OnOddOrEvenDaysRecurrenceSettings.new(
        type: :on_odd_or_even_days,
        time: time,
        odd_or_even: conditional_params[:odd_or_even].to_sym
      )
    end
  end

  attr_reader :type
  attr_accessor :time

  def initialize(
    type:,
    time:
  )
    @type = type
    @time = time
  end
end
