require "swagger_helper"

RSpec.describe "tasks", type: :request do
  path "/tasks" do
    get("list tasks") do
      tags "Task management"

      parameter name: :since_date,
        in: :query,
        type: :string,
        example: "1970-01-01",
        description: "Start date to filter by (inclusive)",
        required: false
      parameter name: :until_date,
        in: :query,
        type: :string,
        example: "2170-01-01",
        description: "End date to filter by (exclusive)",
        required: false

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
            }
          },
          required: %w[tasks]


        context "when filter is not specified" do
          before do
            create :db_task, :recurs_every_nth_day
            create :db_task, :recurs_monthly, :with_tags
            create :db_task, :occurs_on_dates
            create :db_task, :recurs_on_odd_days
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["tasks"].size).to eq(4)
          end
        end

        context "when filter is specified" do
          before do
            create :db_task, :occurs_on_dates, dates: [ "2070-01-01" ]
            create :db_task, :occurs_on_dates, dates: [ "2070-01-15" ]
            create :db_task, :occurs_on_dates, dates: [ "2070-01-29" ]
          end

          let(:since_date) { "2070-01-08" }
          let(:until_date) { "2070-01-16" }

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["tasks"].size).to eq(1)
          end
        end
      end

      response(422, "unprocessable entity") do
        produces "application/json"

        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "invalid since_date",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:since_date) { "foobar" }
        let(:until_date) { "2026-01-03" }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end

    post("create task") do
      tags "Task management"

      consumes "application/json"

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          title: {
            type: :string,
            description: "Title of the task to be created",
            example: "Example title"
          },
          description: {
            type: :string,
            description: "Description of the task to be created",
            example: "Example description"
          },
          date_span: {
            type: :object,
            properties: {
              since: {
                type: :string,
                example: "2070-01-01",
                description: "Date since which the task should be relevant (inclusive)"
              },
              upto: {
                type: :string,
                example: "2070-02-01",
                description: "Date upto which the task should be relevant (exclusive)"
              }
            },
            required: %w[since upto],
            description: "Ignored and overwritten by system if recurrence.type: 'on_date'"
          },
          recurrence: {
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
                description: "Time (hh:mm) at which the task should be scheduled"
              },
              n: {
                type: :integer,
                example: 1,
                description: "Number of days in recurrence cycle (required if type: 'every_nth_day')"
              },
              day_of_month: {
                type: :integer,
                example: 1,
                description: "Day of month at which the task occurs (1 to 31, inclusive) (required if type: 'monthly')"
              },
              dates: {
                type: :array,
                items: {
                  type: :string,
                  example: "2070-01-01",
                  description: "Date at which the task occurs"
                },
                description: "Required if type: 'on_date'"
              },
              odd_or_even: {
                type: :string,
                enum: %w[odd even],
                example: "odd",
                description: "Specifies if task occurs on 'odd' or 'even' days (required if type: 'on_odd_or_even_days')"
              }
            },
            required: %w[type time]
          }
        },
        required: %w[title description recurrence]
      }

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            id: {
              type: :integer,
              example: 1,
              description: "Id of the created task"
            },
            title: {
              type: :string,
              example: "Example title",
              description: "Title of the created task"
            },
            description: {
              type: :string,
              example: "Example description",
              description: "Description of the created task"
            },
            tags: {
              type: :array,
              items: {
                  type: :object,
                  properties: {
                    id: {
                      type: :integer,
                      example: 1,
                      description: "Id of the created task's tag"
                    },
                    title: {
                      type: :string,
                      example: "операции",
                      description: "Title of the created task's tag"
                    }
                  },
                  required: %w[id title]
              },
              example: []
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

        context "when creating a task reccurring every n days" do
          let(:task) do
            {
              title: "Foo",
              description: "Bar",
              date_span: {
                since: "2070-01-01",
                upto: "2070-02-01"
              },
              recurrence: {
                type: "every_nth_day",
                time: "12:00",
                n: 2
              }
            }
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).not_to be_nil
          end
        end

        context "when creating a task reccurring monthly" do
          let(:task) do
            {
              title: "Foo",
              description: "Bar",
              date_span: {
                since: "2070-01-01",
                upto: "2070-12-01"
              },
              recurrence: {
                type: "monthly",
                time: "12:00",
                day_of_month: 14
              }
            }
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).not_to be_nil
          end
        end

        context "when creating a task occurring on certain dates" do
          let(:task) do
            {
              title: "Foo",
              description: "Bar",
              recurrence: {
                type: "on_date",
                time: "12:00",
                dates: [
                  "2070-01-14"
                ]
              }
            }
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).not_to be_nil
          end
        end

        context "when creating a task reccurring on odd days" do
          let(:task) do
            {
              title: "Foo",
              description: "Bar",
              date_span: {
                since: "2070-01-01",
                upto: "2070-02-01"
              },
              recurrence: {
                type: "on_odd_or_even_days",
                time: "12:00",
                odd_or_even: "odd"
              }
            }
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).not_to be_nil
          end
        end
      end

      response(422, "unprocessable entity") do
        produces "application/json"

        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "can't create a task in the past",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            recurrence: {
              type: "on_date",
              time: "12:00",
              dates: [
                "borked_date"
              ]
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end
  end

  path "/tasks/{id}" do
    parameter name: "id",
      in: :path,
      type: :string,
      example: 1,
      description: "Id of the task",
      required: true

    get("show task") do
      tags "Task management"

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            id: {
              type: :integer,
              example: 1,
              description: "Id of the requested task"
            },
            title: {
              type: :string,
              example: "Example title",
              description: "Title of the requested task"
            },
            description: {
              type: :string,
              example: "Example description",
              description: "Description of the requested task"
            },
            tags: {
              type: :array,
              items: {
                  type: :object,
                  properties: {
                    id: {
                      type: :integer,
                      example: 1,
                      description: "Id of the requested task's tag"
                    },
                    title: {
                      type: :string,
                      example: "операции",
                      description: "Title of the requested task's tag"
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
                  example: "2070-02-01",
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

        let(:id) { task.id }
        let(:task) { create :db_task, :recurs_monthly, :with_tags }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
        end
      end

      response(404, "not found") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task not found",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { 67 }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end

    put("update task") do
      tags "Task management"

      consumes "application/json"

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          title: {
            type: :string,
            description: "New title of the task to be updated",
            example: "Updated title"
          },
          description: {
            type: :string,
            description: "New description of the task to be updated",
            example: "Updated description"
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
                example: "2070-02-01",
                description: "Date upto which the task is relevant (exclusive)"
              }
            },
            required: %w[since upto]
          },
          recurrence: {
            type: :object,
            properties: {
              time: {
                type: :string,
                example: "12:00",
                description: "Time (hh:mm) at which the task is scheduled"
              }
            },
            required: %w[type time]
          }
        },
        required: %w[title description date_span recurrence]
      }

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            id: {
              type: :integer,
              example: 1,
              description: "Id of the updated task"
            },
            title: {
              type: :string,
              example: "Updated title",
              description: "Title of the updated task"
            },
            description: {
              type: :string,
              example: "Updated description",
              description: "Description of the updated task"
            },
            tags: {
              type: :array,
              items: {
                  type: :object,
                  properties: {
                    id: {
                      type: :integer,
                      example: 1,
                      description: "Id of the updated task's tag"
                    },
                    title: {
                      type: :string,
                      example: "операции",
                      description: "Title of the updated task's tag"
                    }
                  },
                  required: %w[id title]
              },
              example: []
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
              required: %w[since upto],
              description: "Can only be extended"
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


        let(:id) { existing_task.id }
        let(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            :with_tags,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01"
        end
        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            date_span: {
              since: "2070-01-01",
              upto: "2070-03-01"
            },
            recurrence: {
              time: "17:00"
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["recurrence_settings"]["time"]).to eq("17:00")
        end
      end

      response(404, "not found") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task not found",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { 67 }
        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            date_span: {
              since: "2070-01-01",
              upto: "2070-03-01"
            },
            recurrence: {
              time: "17:00"
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end

      response(422, "unprocessable entity") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "invalid status update",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { existing_task.id }
        let(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            :with_tags,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01"
        end
        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            date_span: {
              since: "2070-01-01",
              upto: "2070-01-14"
            },
            recurrence: {
              time: "17:00"
            }
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end

    delete("delete task") do
      tags "Task management"

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            id: {
              type: :integer,
              example: 1,
              description: "Id of the deleted task"
            },
            title: {
              type: :string,
              example: "Example title",
              description: "Title of the deleted task"
            },
            description: {
              type: :string,
              example: "Example description",
              description: "Description of the deleted task"
            },
            tags: {
              type: :array,
              items: {
                  type: :object,
                  properties: {
                    id: {
                      type: :integer,
                      example: 1,
                      description: "Id of the deleted task's tag"
                    },
                    title: {
                      type: :string,
                      example: "операции",
                      description: "Title of the deleted task's tag"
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
                  description: "Date since which the task was relevant (inclusive)"
                },
                upto: {
                  type: :string,
                  example: "2070-02-01",
                  description: "Date upto which the task was relevant (exclusive)"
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
                  description: "Time (hh:mm) at which the task was scheduled"
                },
                n: {
                  type: :integer,
                  example: 1,
                  description: "Number of days in recurrence cycle (present if type: 'every_nth_day')"
                },
                day_of_month: {
                  type: :integer,
                  example: 1,
                  description: "Day of month at which the task used to occur (1 to 31, inclusive) (present if type: 'monthly')"
                },
                dates: {
                  type: :array,
                  items: {
                    type: :string,
                    example: "2070-01-01",
                    description: "Date at which the task used to occur (present if type: 'on_date')"
                  }
                },
                odd_or_even: {
                  type: :string,
                  enum: %w[odd even],
                  example: "odd",
                  description: "Specifies if task used to occur on 'odd' or 'even' days (present if type: 'on_odd_or_even_days')"
                }
              },
              required: %w[type time]
            }
          },
          required: %w[id title description tags date_span recurrence_settings]


        let(:id) { existing_task.id }
        let(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            :with_tags,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01"
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
        end
      end

      response(404, "not found") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task not found",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { 67 }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end

      response(422, "unprocessable entity") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task has recorded instances",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { existing_task.id }
        let(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            :with_tags,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01",
            db_task_instances: create_list(:db_task_instance, 1)
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end
  end

  path "/tasks/{id}/assign_tag" do
    parameter name: "id",
      in: :path,
      type: :string,
      example: 1,
      description: "Id of the task",
      required: true

    post("assign tag to task") do
      tags "Task management"

      consumes "application/json"

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          tag: {
            type: :object,
            properties: {
              title: {
                type: :string,
                example: "операции",
                description: "Title of the tag to be assigned to the task"
              }
            },
            required: %i[title]
          }
        },
        required: %i[tag]
      }

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            id: {
              type: :integer,
              example: 1,
              description: "Id of the task"
            },
            title: {
              type: :string,
              example: "Example title",
              description: "Title of the task"
            },
            description: {
              type: :string,
              example: "Example description",
              description: "Description of the task"
            },
            tags: {
              type: :array,
              items: {
                  type: :object,
                  properties: {
                    id: {
                      type: :integer,
                      example: 1,
                      description: "Id of the task's tag"
                    },
                    title: {
                      type: :string,
                      example: "операции",
                      description: "Title of the task's tag"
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
                  example: "2070-02-01",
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

        let(:id) { existing_task.id }
        let(:task) { { tag: { title: "новый тег" } } }

        context "when tag is not assigned to the task yet" do
        let!(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01",
            db_task_instances: create_list(:db_task_instance, 1)
        end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).to eq(id)
            expect(data["tags"].first["title"]).to eq("новый тег")
          end
        end

        context "when tag is already assigned to the task" do
          let!(:existing_task) do
            create :db_task,
              :recurs_every_nth_day,
              db_tags: [ create(:db_tag, title: "новый тег") ],
              scheduled_at: "12:00",
              spans_since: "2070-01-01",
              spans_upto: "2070-02-01"
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).to eq(id)
            expect(data["tags"].size).to eq(1)
          end
        end
      end

      response(404, "not found") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task not found",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { 67 }
        let(:task) { { tag: { title: "новый тег" } } }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end

      response(422, "unprocessable entity") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "tag title can't be empty",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { existing_task.id }
        let(:task) { { tag: { title: "" } } }
        let(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            :with_tags,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01"
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end
  end

  path "/tasks/{id}/unassign_tag" do
    parameter name: "id",
      in: :path,
      type: :string,
      example: 1,
      description: "Id of the task",
      required: true

    delete("unassign tag from task") do
      tags "Task management"

      consumes "application/json"

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          tag: {
            type: :object,
            properties: {
              title: {
                type: :string,
                example: "тег для удаления",
                description: "Title of the tag to be unassigned from the task"
              }
            },
            required: %i[title]
          }
        },
        required: %i[tag]
      }

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            id: {
              type: :integer,
              example: 1,
              description: "Id of the task"
            },
            title: {
              type: :string,
              example: "Example title",
              description: "Title of the task"
            },
            description: {
              type: :string,
              example: "Example description",
              description: "Description of the task"
            },
            tags: {
              type: :array,
              items: {
                  type: :object,
                  properties: {
                    id: {
                      type: :integer,
                      example: 1,
                      description: "Id of the task's tag"
                    },
                    title: {
                      type: :string,
                      example: "операции",
                      description: "Title of the task's tag"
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
                  example: "2070-02-01",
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

        let(:id) { existing_task.id }
        let(:task) { { tag: { title: "тег для удаления" } } }
        let!(:existing_task) do
          create :db_task,
            :recurs_every_nth_day,
            db_tags: [ create(:db_tag, title: "тег для удаления") ],
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01"
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["tags"]).to be_empty
        end
      end

      response(404, "not found") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task not found",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        context "when task is not found" do
          let(:id) { 67 }
          let(:task) { { tag: { title: "тег для удаления" } } }

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["errors"]).not_to be_nil
          end
        end

        context "when tag is not found" do
          let(:id) { existing_task.id }
          let(:task) { { tag: { title: "тег для удаления" } } }
          let!(:existing_task) do
            create :db_task,
              :recurs_every_nth_day,
              scheduled_at: "12:00",
              spans_since: "2070-01-01",
              spans_upto: "2070-02-01"
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["errors"]).not_to be_nil
          end
        end
      end
    end
  end

  path "/tasks/{id}/instances/{date}" do
    parameter name: "id",
      in: :path,
      type: :string,
      example: 1,
      description: "Id of the task",
      required: true
    parameter name: "date",
      in: :path,
      type: :string,
      example: "2070-01-01",
      description: "Date of the task instance",
      required: true

    put("edit specifics of task on a particular date") do
      tags "Task management"

      consumes "application/json"

      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          status: {
            type: :string,
            enum: %w[created in_work paused completed canceled],
            description: "Status of the task on the particular date",
            example: "canceled"
          }
        },
        required: %w[status]
      }

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            task_id: {
              type: :integer,
              description: "Id of the task",
              example: 1
            },
            date: {
              type: :string,
              description: "Date of task instance",
              example: "2070-01-01"
            },
            status: {
              type: :string,
              enum: %w[created in_work paused completed canceled],
              description: "New status of the task on the particular date",
              example: "canceled"
            }
          },
          required: %w[task_id date status]

          let(:id) { existing_task.id }
          let(:date) { existing_task.spans_since }
          let(:task) do
            { status: :canceled }
          end

          let(:existing_task) do
            create :db_task,
              :recurs_every_nth_day,
              scheduled_at: "12:00",
              spans_since: "2070-01-01",
              spans_upto: "2070-02-01"
          end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["status"]).to eq("canceled")
        end
      end

      response(404, "not found") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "task not found",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

          let(:id) { 67 }
          let(:date) { "2070-01-01" }
          let(:task) do
            { status: :canceled }
          end

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["errors"]).not_to be_nil
          end
      end

      response(422, "unprocessable entity") do
        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "no instance on requested date",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { existing_task.id }
        let(:date) { "2070-01-02" }
        let(:task) do
          { status: :canceled }
        end
        let(:existing_task) do
          create :db_task,
            :recurs_monthly,
            day_of_month: 1,
            scheduled_at: "12:00",
            spans_since: "2070-01-01",
            spans_upto: "2070-02-01"
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end
  end
end
