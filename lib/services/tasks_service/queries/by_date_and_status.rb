class Services::TasksService::Queries::ByDateAndStatus
  attr_reader :since_date,
    :until_date,
    :status,
    :errors

  def initialize(since_date:, until_date:, status:)
    @since_date = since_date
    @until_date = until_date
    @status = status

    @errors = []
  end

  def validate!(*validators)
    @errors =
      validators
        .map { |validator| validator.errors(self) }
        .flatten
        .compact
  end
end
