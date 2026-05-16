class Tags::TagsViewModel
  attr_reader :tags

  def initialize(tags:)
    @tags = tags
  end

  def as_json
    { "tags": tags }
  end
end
