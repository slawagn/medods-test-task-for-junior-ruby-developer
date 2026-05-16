class Services::TagsService
  def initialize(tags_repository:)
    @_tags_repository = tags_repository
  end

  def all
    @_tags_repository.all
  end

  def prune_orphans
    @_tags_repository.prune_orphans(except_titles: Domain::Tag::PROTECTED_TITLES)
  end
end
