class TagsController < ApplicationController
  def initialize
    @_tags_service =
      Services::TagsService.new(
        tags_repository: TagsRepository.new
      )
  end

  def index
    tags = @_tags_service.all

    render json:
      Tags::TagsViewModel.new(
        tags: tags.map { |tag| Tags::TagViewModel.new(tag) }
      )
  end

  def prune_orphans
    pruned_tags = @_tags_service.prune_orphans

    render json:
      Tags::TagsViewModel.new(
        tags: pruned_tags.map { |tag| Tags::TagViewModel.new(tag) }
      )
  end
end
