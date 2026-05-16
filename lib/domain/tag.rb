class Domain::Tag
  include Mixins::Validatable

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
