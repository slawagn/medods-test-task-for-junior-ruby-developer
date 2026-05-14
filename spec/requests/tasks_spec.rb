require 'swagger_helper'

RSpec.describe 'tasks', type: :request do
  path '/tasks' do
    get('list tasks') do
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
        example: "created",
        description: "Status to filter by",
        required: false

      before do
        create :db_task, status: :created, scheduled_at: Time.zone.parse("2026-01-01")
        create :db_task, status: :created, scheduled_at: Time.zone.parse("2026-01-02")
        create :db_task, status: :in_work, scheduled_at: Time.zone.parse("2026-01-02")
        create :db_task, status: :created, scheduled_at: Time.zone.parse("2026-01-03")
      end

      response(200, 'successful') do
        let(:since_date) { "2026-01-02" }
        let(:until_date) { "2026-01-03" }
        let(:status) { :created }

        # after do |example|
        #   example.metadata[:response][:content] = {
        #     'application/json' => {
        #       example: JSON.parse(response.body, symbolize_names: true)
        #     }
        #   }
        # end

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["tasks"].size).to eq(1)
        end
      end

      response(422, 'unprocessable entity') do
        let(:since_date) { "foobar" }
        let(:until_date) { "2026-01-03" }
        let(:status) { :nonexistent_status }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end

    post('create task') do
      consumes 'application/json'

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

      response(200, 'successful') do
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

      response(422, 'unprocessable entity') do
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

  path '/tasks/{id}' do
    parameter name: 'id',
      in: :path,
      type: :string,
      example: 1,
      description: 'Id of the task',
      required: true

    get('show task') do
      response(200, 'successful') do
        let(:id) { task.id }
        let(:task) { create :db_task, status: :created }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["status"]).to eq("created")
        end
      end

      response(404, 'not found') do
        let(:id) { 67 }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end

    put('update task') do
      consumes 'application/json'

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
            example: "in_work"
          }
        },
        required: %w[title description scheduled_at]
      }

      response(200, 'successful') do
        let(:id) { existing_task.id }
        let(:task) do
          {
            title: "Foo",
            description: "Bar",
            scheduled_at: "1970-01-01",
            status: :in_work
          }
        end
        let(:existing_task) { create :db_task, status: :created }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["status"]).to eq("in_work")
        end
      end

      response(404, 'not found') do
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

      response(422, 'unprocessable entity') do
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

    delete('delete task') do
      response(200, 'successful') do
        let(:id) { existing_task.id }
        let(:existing_task) { create :db_task, status: :canceled }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["id"]).to eq(id)
          expect(data["status"]).to eq("canceled")
        end
      end

      response(404, 'not found') do
        let(:id) { 67 }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end

      response(422, 'unprocessable entity') do
        let(:id) { existing_task.id }
        let(:existing_task) { create :db_task, status: :created }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["errors"]).not_to be_nil
        end
      end
    end
  end
end
