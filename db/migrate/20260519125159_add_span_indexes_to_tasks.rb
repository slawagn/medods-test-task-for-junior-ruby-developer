class AddSpanIndexesToTasks < ActiveRecord::Migration[8.1]
  def change
    add_index :tasks, :spans_since
    add_index :tasks, :spans_upto
  end
end
