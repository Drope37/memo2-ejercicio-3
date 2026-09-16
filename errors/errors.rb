class ApplicationError < StandardError
  DEFAULT_MESSAGE = 'Please review the errors'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class DuplicatedApplicationError < StandardError
  DEFAULT_MESSAGE = 'You cannot apply to the same job offer twice'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class AgeRestrictionApplicationError < StandardError
  DEFAULT_MESSAGE = 'You need to be at least 18 years old to apply for a job'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class InexistentOfferError < StandardError
  DEFAULT_MESSAGE = 'Inexistent offer'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end

class UnauthorizedOfferAccessError < StandardError
  DEFAULT_MESSAGE = 'Unauthorized offer access'.freeze

  def initialize(msg = DEFAULT_MESSAGE)
    super
  end
end
