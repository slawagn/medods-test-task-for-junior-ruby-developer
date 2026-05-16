class TagsRepository
  def prune_orphans(except_titles:)
    db_tags =
      DbTag
        .left_outer_joins(:db_task)
        .where(db_task: { id: nil })
        .where.not(title: except_titles)
        .destroy_all

    db_tags.map { |db_tag| from_db_tag(db_tag) }
  end

  private

  def from_db_tag(db_tag)
    Domain::Tag.new(
      id: db_tag.id,
      title: db_tag.title
    )
  end
end
