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
