class DbTag < ApplicationRecord
  self.table_name = "tags"

  has_and_belongs_to_many :db_task,
    foreign_key: :tag_id,
    association_foreign_key: :task_id
end
