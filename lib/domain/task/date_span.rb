class Domain::Task::DateSpan
  include Mixins::Validatable

  def self.construct(
    recurrence_settings,
    date_span_params
  )
    case recurrence_settings.type
    when :every_nth_day
      # TODO cut date span in such way that "last" is last occurrence + 1 day
    when :monthly
      # TODO cut date span in such way that the first occurrence is "since"
      # and the last occurrence is "upto" - 1 day
    when :on_date
      since = recurrence_settings.dates.first
      upto = recurrence_settings.dates.last + 1.day

      return new(since: since, upto: upto)
    when :on_odd_or_even_days
      # TODO cut the last day from date span if there is no occurrence on said day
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
