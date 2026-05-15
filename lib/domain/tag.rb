class Domain::Tag
  attr_reader :id,
    :title

  def initialize(
    id: nil,
    title:
  )
    @id = id
    @title = title
  end
end
