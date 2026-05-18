class AddDateSpanToTasks < ActiveRecord::Migration[8.1]
  def change
    add_column :tasks, :spans_since, :date, null: false
    add_column :tasks, :spans_upto, :date, null: false
  end
end
