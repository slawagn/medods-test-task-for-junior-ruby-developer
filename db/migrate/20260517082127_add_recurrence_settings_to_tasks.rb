class AddRecurrenceSettingsToTasks < ActiveRecord::Migration[8.1]
  def change
    add_column :tasks, :recurrence_type, :integer, null: false
    add_column :tasks, :recurrence_pattern, :string, null: false
    change_column :tasks, :scheduled_at, :time, null: false
  end
end
