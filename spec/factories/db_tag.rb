FactoryBot.define do
  factory :db_tag do
    sequence(:title) { |n| "Tag #{n} title" }
  end
end
