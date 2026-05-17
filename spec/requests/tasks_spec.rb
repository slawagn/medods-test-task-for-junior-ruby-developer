require "swagger_helper"

RSpec.describe "tasks", type: :request do
  path "/tasks" do
    get("list tasks") do
      tags "Task management"

      parameter name: :since_date,
        in: :query,
        type: :string,
        example: "1970-01-01",
        description: "Start date to filter by",
        required: false
      parameter name: :until_date,
        in: :query,
        type: :string,
        example: "2170-01-01",
        description: "End date to filter by (exclusive)",
        required: false
      parameter name: :status,
        in: :query,
        type: :string,
        enum: %w[created in_work paused completed canceled],
        example: "created",
        description: "Status to filter by",
        required: false

      before do
        create :db_task, status: :created, scheduled_at: Time.zone.parse("2026-01-01")
        create :db_task, :with_tags, status: :created, scheduled_at: Time.zone.parse("2026-01-02")
        create :db_task, status: :in_work, scheduled_at: Time.zone.parse("2026-01-02")
        create :db_task, status: :created, scheduled_at: Time.zone.parse("2026-01-03")
      end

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
                  scheduled_at: {
                    type: :string,
                    example: "2070-01-01T00:00:00.000Z",
                    description: "Date a task is scheduled to"
                  },
                  status: {
                    type: :string,
                    enum: %w[created in_work paused completed canceled],
                    example: "in_work",
                    description: "Status of a task"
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
                  }
                },
                required: %w[id title description scheduled_at status tags]
              }
            }
          },
          required: %w[tasks]

        let(:since_date) { "2026-01-02" }
        let(:until_date) { "2026-01-03" }
        let(:status) { :created }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["tasks"].size).to eq(1)
        end
      end

      response(422, "unprocessable entity") do
        produces "application/json"

        schema type: :object,
          properties: {
            errors: {
              type: :string,
              example: "invalid since_date, invalid status",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:since_date) { "foobar" }
        let(:until_date) { "2026-01-03" }
        let(:status) { :nonexistent_status }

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
          scheduled_at: {
            type: :string,
            description: "Scheduled date of the task to be created",
            example: "2070-01-01"
          }
        },
        required: %w[title description scheduled_at]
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
            scheduled_at: {
              type: :string,
              example: "2070-01-01T00:00:00.000Z",
              description: "Date the created task is scheduled to"
            },
            status: {
              type: :string,
              enum: %w[created],
              example: "created",
              description: "Status of the created task"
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
            }
          },
          required: %w[id title description scheduled_at status tags]

        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            scheduled_at: "3000-01-01"
          }
        end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).not_to be_nil
          expect(data["status"]).to eq("created")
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
            scheduled_at: "borked date"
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
            scheduled_at: {
              type: :string,
              example: "2070-01-01T00:00:00.000Z",
              description: "Date the requested task is scheduled to"
            },
            status: {
              type: :string,
              enum: %w[created in_work paused completed canceled],
              example: "in_work",
              description: "Status of the requested task"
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
            }
          },
          required: %w[id title description scheduled_at status tags]

        let(:id) { task.id }
        let(:task) { create :db_task, :with_tags, status: :created }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["status"]).to eq("created")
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
          scheduled_at: {
            type: :string,
            description: "New scheduled date of the task to be updated",
            example: "2071-01-01"
          },
          status: {
            type: :string,
            description: "New status of the task to be updated",
            enum: %w[created in_work paused completed canceled],
            example: "in_work"
          }
        },
        required: %w[title description scheduled_at status]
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
            scheduled_at: {
              type: :string,
              example: "2071-01-01T00:00:00.000Z",
              description: "Date the updated task is scheduled to"
            },
            status: {
              type: :string,
              enum: %w[created in_work paused completed canceled],
              example: "in_work",
              description: "Status of the updated task"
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
              }
            }
          },
          required: %w[id title description scheduled_at status tags]

        let(:id) { existing_task.id }
        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            scheduled_at: "1970-01-01",
            status: :in_work
          }
        end
        let(:existing_task) { create :db_task, :with_tags, status: :created }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["status"]).to eq("in_work")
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
            scheduled_at: "1970-01-01",
            status: :in_work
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
        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            scheduled_at: "1970-01-01",
            status: :nonexistent_status
          }
        end
        let(:existing_task) { create :db_task, status: :created }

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
            scheduled_at: {
              type: :string,
              example: "2071-01-01T00:00:00.000Z",
              description: "Date the deleted task was scheduled to"
            },
            status: {
              type: :string,
              enum: %w[canceled],
              example: "canceled",
              description: "Last status of the deleted task"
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
            }
          },
          required: %w[id title description scheduled_at status tags]

        let(:id) { existing_task.id }
        let(:existing_task) { create :db_task, :with_tags, status: :canceled }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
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
              example: "can't delete a task with status other than 'canceled'",
              description: "error messages separated by a comma with a whitespace"
            }
          },
          required: %w[errors]

        let(:id) { existing_task.id }
        let(:existing_task) { create :db_task, status: :created }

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
            scheduled_at: {
              type: :string,
              example: "2071-01-01T00:00:00.000Z",
              description: "Date the task is scheduled to"
            },
            status: {
              type: :string,
              enum: %w[created in_work paused completed canceled],
              example: "canceled",
              description: "Status of the task"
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
            }
          },
          required: %w[id title description scheduled_at status tags]

        let(:id) { existing_task.id }
        let(:task) { { tag: { title: "новый тег" } } }

        context "when tag is not assigned to the task yet" do
          let!(:existing_task) { create :db_task }

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["id"]).to eq(id)
            expect(data["tags"].first["title"]).to eq("новый тег")
          end
        end

        context "when tag is already assigned to the task" do
          let!(:existing_task) do
            create :db_task,
              db_tags: [ create(:db_tag, title: "новый тег") ]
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
        let!(:existing_task) { create :db_task }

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
            scheduled_at: {
              type: :string,
              example: "2071-01-01T00:00:00.000Z",
              description: "Date the task is scheduled to"
            },
            status: {
              type: :string,
              enum: %w[created in_work paused completed canceled],
              example: "canceled",
              description: "Status of the task"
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
            }
          },
          required: %w[id title description scheduled_at status tags]

        let(:id) { existing_task.id }
        let(:task) { { tag: { title: "тег для удаления" } } }
        let!(:existing_task) do
          create :db_task,
            db_tags: [ create(:db_tag, title: "тег для удаления") ]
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
          let!(:existing_task) { create :db_task }

          run_test! do |response|
            data = JSON.parse(response.body)

            expect(data["errors"]).not_to be_nil
          end
        end
      end
    end
  end
end
