class Domain::Tag::Validators::GeneralValidator
  def errors(tag)
    errs = []

    if tag.title.empty?
      errs << "tag title can't be empty"
    end

    errs
  end
end
