class TaskInstancesRepository
  def find_by(task_id:, date:)
    db_instance = DbTaskInstance.find_by(db_task_id: task_id, date: date)

    if db_instance
      from_db_instance(db_instance)
    else
      nil
    end
  end

  def save(task_instance)
    db_task_instance =
      DbTaskInstance.find_by(id: task_instance.id)

    db_task_instance ||= DbTaskInstance.new

    db_task_instance.assign_attributes(
      db_task_id: task_instance.task_id,
      date: task_instance.date,
      status: task_instance.status
    )

    db_task_instance.save!

    from_db_instance(db_task_instance)
  end

  def from_db_instance(db_instance)
    Domain::Schedule::TaskInstance.new(
      id: db_instance.id,
      task_id: db_instance.db_task_id,
      date: db_instance.date,
      status: db_instance.status
    )
  end
end
