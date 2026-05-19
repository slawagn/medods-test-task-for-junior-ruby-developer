FactoryBot.define do
  factory :db_task_instance do
    db_task { build :db_task, :recurs_every_nth_day }
    status { :canceled }
    date { db_task.spans_since }
  end
end
