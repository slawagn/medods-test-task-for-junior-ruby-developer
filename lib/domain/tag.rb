class Domain::Tag
  include Mixins::Validatable

  PROTECTED_TITLES = %w[отчётность операции звонок]

  attr_reader :id,
    :title

  def initialize(
    id: nil,
    title:
  )
    @id = id
    @title = title.downcase
  end
end
