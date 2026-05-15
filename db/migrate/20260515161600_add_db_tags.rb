class AddDbTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.string :title, null: false

      t.timestamps

      t.index :title, unique: true
    end

    create_join_table :tasks, :tags do |t|
      t.index [ :task_id, :tag_id ]
      t.index [ :tag_id, :task_id ]
    end
  end
end
