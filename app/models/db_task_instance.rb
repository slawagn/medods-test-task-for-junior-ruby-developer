class DbTaskInstance < ApplicationRecord
  self.table_name = "task_instances"

  belongs_to :db_task

  enum :status,
    {
      created: 0,
      in_work: 1,
      paused: 2,
      completed: 3,
      canceled: 4
    }
end
