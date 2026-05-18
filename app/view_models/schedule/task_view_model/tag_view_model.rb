class Schedule::TaskViewModel::TagViewModel
  attr_reader :id,
    :title

  def initialize(tag)
    @id = tag.id
    @title = tag.title
  end

  def as_json
    {
      id: id,
      title: title
    }
  end
end
