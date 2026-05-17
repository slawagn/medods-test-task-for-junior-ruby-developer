class Domain::Task::RecurrenceSettings::OnOddOrEvenDaysRecurrenceSettings < Domain::Task::RecurrenceSettings::Base
  attr_reader :odd_or_even

  def initialize(
    type:,
    time:,
    odd_or_even:
  )
    super(type: type, time: time)

    @odd_or_even = odd_or_even
  end
end
