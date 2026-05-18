class Domain::Task::DateSpan
  include Mixins::Validatable

  def self.construct(
    recurrence_settings,
    date_span_params
  )
    if recurrence_settings.type === :on_date
      since = recurrence_settings.dates.first
      upto = recurrence_settings.dates.last + 1.day

      return new(since: since, upto: upto)
    end

    if date_span_params.nil?
      return nil
    end

    new(
      since: Date.new(*date_span_params["since"].split("-").map(&:to_i)),
      upto: Date.new(*date_span_params["upto"].split("-").map(&:to_i)),
    )
  end

  attr_reader :since,
    :upto

  def initialize(
    since:,
    upto:
  )
    @since = since
    @upto = upto
  end
end
