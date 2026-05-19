require "swagger_helper"

RSpec.describe "schedule", type: :request do
  path "/schedule" do
    get("fetch the schedule") do
      tags "Schedule"

      parameter name: :since_date,
        in: :query,
        type: :string,
        example: "2070-01-01",
        description: "Start date to filter by (inclusive)",
        required: true
      parameter name: :until_date,
        in: :query,
        type: :string,
        example: "2070-02-01",
        description: "End date to filter by (exclusive)",
        required: true

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            tasks: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: {
                    type: :integer,
                    example: 1,
                    description: "Id of a task"
                  },
                  title: {
                    type: :string,
                    example: "Example title",
                    description: "Title of a task"
                  },
                  description: {
                    type: :string,
                    example: "Example description",
                    description: "Description of a task"
                  },
                  tags: {
                    type: :array,
                    items: {
                      type: :object,
                      properties: {
                        id: {
                          type: :integer,
                          example: 1,
                          description: "Id of a task's tag"
                        },
                        title: {
                          type: :string,
                          example: "операции",
                          description: "Title of a task's tag"
                        }
                      },
                      required: %w[id title]
                    }
                  },
                  date_span: {
                    type: :object,
                    properties: {
                      since: {
                        type: :string,
                        example: "2070-01-01",
                        description: "Date since which the task is relevant (inclusive)"
                      },
                      upto: {
                        type: :string,
                        example: "2070-01-01",
                        description: "Date upto which the task is relevant (exclusive)"
                      }
                    },
                    required: %w[since upto]
                  },
                  recurrence_settings: {
                    type: :object,
                    properties: {
                      type: {
                        type: :string,
                        enum: %w[every_nth_day monthly on_date on_odd_or_even_days],
                        example: "every_nth_day",
                        description: "Type of recurrence"
                      },
                      time: {
                        type: :string,
                        example: "12:00",
                        description: "Time (hh:mm) at which the task is scheduled"
                      },
                      n: {
                        type: :integer,
                        example: 1,
                        description: "Number of days in recurrence cycle (present if type: 'every_nth_day')"
                      },
                      day_of_month: {
                        type: :integer,
                        example: 1,
                        description: "Day of month at which the task occurs (1 to 31, inclusive) (present if type: 'monthly')"
                      },
                      dates: {
                        type: :array,
                        items: {
                          type: :string,
                          example: "2070-01-01",
                          description: "Date at which the task occurs (present if type: 'on_date')"
                        }
                      },
                      odd_or_even: {
                        type: :string,
                        enum: %w[odd even],
                        example: "odd",
                        description: "Specifies if task occurs on 'odd' or 'even' days (present if type: 'on_odd_or_even_days')"
                      }
                    },
                    required: %w[type time]
                  }
                },
                required: %w[id title description tags date_span recurrence_settings]
              }
            },
            days: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  date: {
                    type: :string,
                    example: "2070-01-01",
                    description: "A calendar date"
                  },
                  task_instances: {
                    type: :array,
                    items: {
                      type: :object,
                      properties: {
                        task_id: {
                          type: :integer,
                          example: 1,
                          description: "Id of a task that is scheduled on the calendar date"
                        },
                        status: {
                          type: :string,
                          enum: %w[created in_work paused completed canceled],
                          example:  "created",
                          desctiption: "Status of a task instance on the calendar date"
                        }
                      },
                      required: %w[task_id status]
                    }
                  }
                },
                required: %w[date task_instances]
              }
            }
          },
          required: %w[tasks days]

        let(:since_date) { "2070-01-01" }
        let(:until_date) { "2070-02-01" }

        before do
          db_task =
            create :db_task,
              :occurs_on_dates,
              dates: [ "2070-01-01", "2070-01-02" ]
          db_task.db_task_instances.create(date: "2070-01-02", status: :canceled)
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["days"].size).to eq(2)
          expect(
            data["days"]
              .map { |d| d["task_instances"] }
              .flatten
              .map { |ti| ti["status"] }
          ).to eq(%w[created canceled])
        end
      end

      response(422, "unprocessable entity") do
        produces "application/json"

        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "can't query by reversed interval",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:since_date) { "2070-03-01" }
        let(:until_date) { "2026-02-01" }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end
  end
end
