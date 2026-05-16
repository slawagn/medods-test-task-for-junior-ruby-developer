class DbTask < ApplicationRecord
  self.table_name = "tasks"

  has_and_belongs_to_many :db_tags,
    -> { order(title: :asc) },
    foreign_key: :task_id,
    association_foreign_key: :tag_id

  enum :status,
    {
      created: 0,
      in_work: 1,
      paused: 2,
      completed: 3,
      canceled: 4
    }
end
