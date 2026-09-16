class JobApplicationDoubleRepository
  @storage = []

  class << self
    attr_accessor :storage
  end

  def save(application)
    application.id ||= self.class.storage.length + 1
    self.class.storage << application
    true
  end

  def exists_for?(job_offer:, email:)
    self.class.storage.any? do |application|
      application.job_offer_id == job_offer.id && application.applicant_email.downcase == email.downcase
    end
  end

  def get_applicants_for(job_offer:)
    self.class.storage.select { |application| application.job_offer_id == job_offer.id }.map(&:applicant)
  end

  def delete_all_for(job_offer)
    self.class.storage.reject! { |application| application.job_offer_id == job_offer.id }
  end
end
