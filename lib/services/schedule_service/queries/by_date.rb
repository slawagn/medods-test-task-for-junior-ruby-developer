class Services::ScheduleService::Queries::ByDate
  include Mixins::Validatable

  attr_reader :since_date,
    :until_date

  def initialize(
    since_date:,
    until_date:
  )
    @since_date = since_date
    @until_date = until_date
  end
end
