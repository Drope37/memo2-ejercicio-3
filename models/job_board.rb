require_relative '../errors/errors'

class JobBoard
  def initialize(job_offer_repository:, job_application_repository:, clock_repository:)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
    @clock_repository = clock_repository
  end

  def apply_to_offer(email:, offer_id:, applicant_name:, applicant_surname:, applicant_birth_date:)
    @job_offer = @job_offer_repository.find(offer_id)
    applicant = Applicant.new(email:, name: applicant_name, surname: applicant_surname,
                              birth_date: applicant_birth_date)
    raise DuplicatedApplicationError if email_has_applied_to?(offer: @job_offer, email: applicant.email)

    @job_application = JobApplication.create_for(applicant:, offer: @job_offer,
                                                 application_date: @clock_repository.current_date)
    @job_application_repository.save(@job_application)
    @job_application.process
  end

  def email_has_applied_to?(email:, offer:)
    @job_application_repository.exists_for?(email:, job_offer: offer)
  end

  def get_job_applicants(offer_id:, user:)
    job_offer = @job_offer_repository.find(offer_id)
    raise UnauthorizedOfferAccessError unless job_offer.owned_by?(user)

    @job_application_repository.get_applicants_for(job_offer:)
  rescue Sequel::NoMatchingRow
    raise InexistentOfferError
  end
end
