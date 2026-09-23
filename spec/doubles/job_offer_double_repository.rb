class JobOfferDoubleRepository
  @storage = []

  class << self
    attr_accessor :storage
  end

  def find(id)
    self.class.storage.find { |job_offer| job_offer.id == id } || raise(InexistentOfferError)
  end

  def save(job_offer)
    job_offer.id = self.class.storage.length + 1
    self.class.storage << job_offer
    true
  end

  def destroy(job_offer)
    self.class.storage.reject! { |offer| offer.id == job_offer.id }
    true
  end
end
