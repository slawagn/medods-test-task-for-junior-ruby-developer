class Services::TasksService::Queries::ByDateAndStatus
  include Mixins::Validatable

  attr_reader :since_date,
    :until_date,
    :status

  def initialize(since_date:, until_date:, status:)
    @since_date = since_date
    @until_date = until_date
    @status = status
  end
end
