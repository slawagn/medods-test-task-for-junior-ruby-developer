FactoryBot.define do
  factory :db_task do
    sequence(:title) { |n| "Task #{n} title" }
    sequence(:description) { |n| "Task #{n} description" }
    scheduled_at { "12:00" }

    spans_since { "2070-01-01" }
    spans_upto { "2070-02-01" }

    trait :recurs_every_nth_day do
      transient do
        n { 1 }
      end

      recurrence_type { :every_nth_day }
      recurrence_pattern { n.to_s }
    end

    trait :recurs_monthly do
      transient do
        day_of_month { 1 }
      end

      recurrence_type { :monthly }
      recurrence_pattern { day_of_month.to_s }
    end

    trait :occurs_on_dates do
      transient do
        dates do
          [
            "2070-01-01",
            "2070-01-15"
          ]
        end
      end

      recurrence_type { :on_date }
      recurrence_pattern { dates.join(",") }
      spans_since { dates.first }
      spans_upto { Date.new(*dates.last.split("-").map(&:to_i)) + 1.day }
    end

    trait :recurs_on_odd_days do
      recurrence_type { :on_odd_or_even_days }
      recurrence_pattern { :o }
    end

    trait :recurs_on_even_days do
      recurrence_type { :on_odd_or_even_days }
      recurrence_pattern { :e }
    end

    trait :with_tags do
      db_tags { build_list :db_tag, 3 }
    end
  end
end
