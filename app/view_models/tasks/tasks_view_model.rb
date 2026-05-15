class Tasks::TasksViewModel
  attr_reader :tasks

  def initialize(tasks:)
    @tasks = tasks
  end

  def as_json
    { "tasks": @tasks }
  end
end
