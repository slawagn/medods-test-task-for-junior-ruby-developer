module Mixins::Validatable
  attr_reader :errors

  def validate!(*validators)
    @errors =
      validators
        .map { |validator| validator.errors(self) }
        .flatten
        .compact
  end
end
