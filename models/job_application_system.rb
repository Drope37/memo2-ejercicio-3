require_relative '../errors/errors'

class JobApplicationSystem
  def initialize(job_offer_repository:, job_application_repository:)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
  end

  def apply_to_offer(email:, offer_id:, applicant_name:, applicant_surname:, applicant_birth_date:)
    @job_offer = @job_offer_repository.find(offer_id)
    raise DuplicatedApplicationError if @job_application_repository.exists_for?(job_offer: @job_offer, email:)

    @job_application = JobApplication.create_for(email:, offer: @job_offer,
                                                 applicant_name:, applicant_surname:,
                                                 applicant_birth_date:)
    @job_application_repository.save(@job_application)
    @job_application.process
  end

  def email_has_applied_to?(email:, offer:)
    @job_application_repository.exists_for?(email:, job_offer: offer)
  end
end
