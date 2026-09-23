class UserDoubleRepository
  @storage = []

  class << self
    attr_accessor :storage
  end

  def save(user)
    user.id ||= self.class.storage.length + 1
    self.class.storage << user
    true
  end
end
