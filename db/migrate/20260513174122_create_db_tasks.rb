class CreateDbTasks < ActiveRecord::Migration[8.1]
  def change
    create_table :tasks do |t|
      t.string :title, null: false
      t.string :description, null: false
      t.datetime :scheduled_at, null: false
      t.integer :status, null: false

      t.timestamps
    end
  end
end
