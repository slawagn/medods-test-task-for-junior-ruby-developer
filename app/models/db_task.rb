class DbTask < ApplicationRecord
  self.table_name = "tasks"

  enum :status,
    {
      created: 0,
      in_work: 1,
      paused: 2,
      completed: 3,
      canceled: 4
    }
end
