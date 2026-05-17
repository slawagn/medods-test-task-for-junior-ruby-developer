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

  path "/tags/prune_orphans" do
    delete("prune orphaned tags") do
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
                    example: "orphan tag",
                    description: "Title of a tag"
                  }
                },
                required: %w[id title]
              }
            }
          },
          required: %w[tags]

        before do
          existing_db_task = create :db_task, :with_tags
          existing_db_task.db_tags << orphan_db_tag
          existing_db_task.db_tags.delete(orphan_db_tag)
        end

        let(:orphan_db_tag) { create(:db_tag) }

        run_test! do |response|
          data = JSON.parse(response.body)

          expect(data["tags"].size).to eq(1)
          expect(data["tags"].first["id"]). to eq(orphan_db_tag.id)
        end
      end
    end
  end
end
