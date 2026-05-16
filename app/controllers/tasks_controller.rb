class TasksController < ApplicationController
  def initialize
    @_tasks_service =
      Services::TasksService.new(
        tasks_repository: TasksRepository.new,
        time_now: Time.zone.now
      )
  end

  def index
    tasks = @_tasks_service.by_date_and_status(
      since_date: params[:since_date],
      until_date: params[:until_date],
      status: params[:status]&.to_sym
    )

    render json:
      Tasks::TasksViewModel.new(
        tasks: tasks.map { |task| Tasks::TaskViewModel.new(task) }
      )
  rescue Services::TasksService::Errors::InvalidTaskQuery => e
    render json: { errors: e }, status: :unprocessable_entity
  end

  def show
    task = @_tasks_service.find(params[:id])

    render json: Tasks::TaskViewModel.new(task)
  rescue Services::TasksService::Errors::TaskNotFound => e
    render json: { errors: e }, status: :not_found
  end

  def create
    task = @_tasks_service.create(
      title: create_task_strong_params[:title],
      description: create_task_strong_params[:description],
      scheduled_at: Time.zone.parse(create_task_strong_params[:scheduled_at])
    )

    render json: Tasks::TaskViewModel.new(task)
  rescue Services::TasksService::Errors::InvalidTaskCreation => e
    render json: { errors: e }, status: :unprocessable_entity
  end

  def update
    task = @_tasks_service.update(
      id: params[:id],
      title: update_task_strong_params[:title],
      description: update_task_strong_params[:description],
      scheduled_at: Time.zone.parse(update_task_strong_params[:scheduled_at]),
      status: update_task_strong_params[:status].to_sym
    )

    render json: Tasks::TaskViewModel.new(task)
  rescue Services::TasksService::Errors::TaskNotFound => e
    render json: { errors: e }, status: :not_found
  rescue Services::TasksService::Errors::InvalidTaskUpdate => e
    render json: { errors: e }, status: :unprocessable_entity
  end

  def destroy
    task = @_tasks_service.destroy(id: params[:id])

    render json: Tasks::TaskViewModel.new(task)
  rescue Services::TasksService::Errors::TaskNotFound => e
    render json: { errors: e }, status: :not_found
  rescue Services::TasksService::Errors::InvalidTaskDestruction => e
    render json: { errors: e }, status: :unprocessable_entity
  end

  def assign_tag
    task =
      @_tasks_service.assign_tag(
        task_id: params[:id],
        tag_title: assign_tag_strong_params[:tag][:title]
      )

    render json: Tasks::TaskViewModel.new(task)
  rescue Services::TasksService::Errors::TaskNotFound => e
    render json: { errors: e }, status: :not_found
  rescue Services::TasksService::Errors::InvalidTag => e
    render json: { errors: e }, status: :unprocessable_entity
  end

  def unassign_tag
    task =
      @_tasks_service.unassign_tag(
        task_id: params[:id],
        tag_title: unassign_tag_strong_params[:tag][:title]
      )

    render json: Tasks::TaskViewModel.new(task)
  rescue Services::TasksService::Errors::TaskNotFound => e
    render json: { errors: e }, status: :not_found
  rescue Services::TasksService::Errors::TagNotFound => e
    render json: { errors: e }, status: :not_found
  end

  private

  def create_task_strong_params
    params.expect(task: %i[title description scheduled_at])
  end

  def update_task_strong_params
    params.expect(task: %i[title description scheduled_at status])
  end

  def assign_tag_strong_params
    params.expect(task: { tag: %i[title] })
  end

  def unassign_tag_strong_params
    params.expect(task: { tag: %i[title] })
  end
end
