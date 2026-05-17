require "swagger_helper"

RSpec.describe "tags", type: :request do
  path "/tags" do
    get("list tags") do
      tags "Tagging"

      response(200, "successful") do
        produces "application/json"

        schema type: :object,
          properties: {
            tags: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: {
                    type: :integer,
                    example: 1,
                    description: "Id of a tag"
                  },
                  title: {
                    type: :string,
                    example: "операции",
                    description: "Title of a tag"
                  }
                },
                required: %w[id title]
              }
            }
          },
          required: %w[tags]

        let!(:existing_db_tags) { create_list :db_tag, 2 }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["tags"].size).to eq(2)
        end
      end
    end
  end
end
