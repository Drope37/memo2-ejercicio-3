class JobOfferDoubleRepository
  @storage = []

  class << self
    attr_accessor :storage
  end

  def save(job_offer)
    job_offer.id = self.class.storage.length + 1
    self.class.storage << job_offer
    true
  end
end
