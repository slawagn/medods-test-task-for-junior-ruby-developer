class Domain::Task
  include Mixins::Validatable

  VALID_STATUSES = [
    :created,
    :in_work,
    :paused,
    :completed,
    :canceled
  ]

  attr_reader :id,
    :title,
    :description,
    :status,
    :tags,
    :date_span,
    :recurrence_settings

  def initialize(
    id: nil,
    title:,
    description:,
    status:,
    tags:,
    date_span:,
    recurrence_settings:
  )
    @id = id
    @title = title
    @description = description
    @status = status
    @tags = tags
    @date_span = date_span
    @recurrence_settings = recurrence_settings
  end

  def validate!(
    *task_validators,
    recurrence_settings_validators:,
    date_span_validators:
  )
    super(*task_validators)

    recurrence_settings.validate!(*recurrence_settings_validators)
    date_span.validate!(*date_span_validators)

    @errors += recurrence_settings.errors + date_span.errors
  end

  def is_on_day?(date)
    if date < date_span.since || date >= date_span.upto
      return false
    end

    case recurrence_settings.type
    when :every_nth_day
      (date - date_span.since).to_i % recurrence_settings.n == 0
    when :monthly
      date.day == recurrence_settings.day_of_month
    when :on_date
      recurrence_settings.dates.include?(date)
    when :on_odd_or_even_days
      case recurrence_settings.odd_or_even
      when :odd
        date.day.odd?
      when :even
        date.day.even?
      end
    end
  end
end
