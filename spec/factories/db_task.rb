FactoryBot.define do
  factory :db_task do
    sequence(:title) { |n| "Task #{n} title" }
    sequence(:description) { |n| "Task #{n} description" }
    status { :created }
    scheduled_at { Time.zone.parse("2070-01-01") }

    trait :with_tags do
      db_tags { build_list :db_tag, 3 }
    end
  end
end
