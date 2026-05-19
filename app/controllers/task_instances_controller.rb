class TaskInstancesController < ApplicationController
  def initialize
    @_task_instances_service =
      Services::TaskInstancesService.new(
        task_instances_repository: TaskInstancesRepository.new
      )
  end

  def update
    task_instance =
      @_task_instances_service.set_instance(
        task_id: params[:id],
        date: Date.new(*params[:date].split("-").map(&:to_i)),
        status: params[:status]
      )

    render json: TaskInstances::TaskInstanceViewModel.new(task_instance)
  rescue Services::TaskInstancesService::Errors::InvalidTaskInstanceUpdate => e
    render json: { errors: e }, status: :unprocessable_entity
  rescue Services::TaskInstancesService::Errors::TaskNotFound => e
    render json: { errors: e }, status: :not_found
  end
end
