class Domain::Tag::Validators::AssignmentValidator
  def errors(tag)
    errs = []

    if tag.title.empty?
      errs << "tag title can't be empty"
    end

    errs
  end
end
