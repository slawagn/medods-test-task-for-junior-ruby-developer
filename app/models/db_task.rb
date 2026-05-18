class DbTask < ApplicationRecord
  self.table_name = "tasks"

  has_and_belongs_to_many :db_tags,
    -> { order(title: :asc) },
    foreign_key: :task_id,
    association_foreign_key: :tag_id

  has_many :db_task_instances,
    dependent: :restrict_with_exception

  enum :recurrence_type,
    {
      every_nth_day: 0,
      monthly: 1,
      on_date: 2,
      on_odd_or_even_days: 3
    }
end
