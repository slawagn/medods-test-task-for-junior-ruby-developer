class CreateDbTaskInstances < ActiveRecord::Migration[8.1]
  def change
    create_table :task_instances do |t|
      t.integer :db_task_id, null: false
      t.date :date, null: false
      t.integer :status, null: false

      t.timestamps

      t.index :db_task_id
      t.index :date
    end

    remove_column :tasks, :status
  end
end
