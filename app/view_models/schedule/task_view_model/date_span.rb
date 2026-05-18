class Schedule::TaskViewModel::DateSpan
  attr_reader :since,
    :upto

  def initialize(date_span)
    @since = date_span.since
    @upto = date_span.upto
  end

  def as_json
    {
      since: since,
      upto: upto
    }
  end
end
