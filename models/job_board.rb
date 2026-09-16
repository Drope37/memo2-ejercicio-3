require_relative '../errors/errors'

class JobBoard
  def initialize(job_offer_repository:, job_application_repository:, clock_repository:)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
    @clock_repository = clock_repository
  end

  def apply_to_offer(email:, offer_id:, applicant_name:, applicant_surname:, applicant_birth_date:)
    @job_offer = find_offer(offer_id)
    applicant = Applicant.new(email:, name: applicant_name, surname: applicant_surname,
                              birth_date: applicant_birth_date)
    raise DuplicatedApplicationError if email_has_applied_to?(offer: @job_offer, email: applicant.email)

    @job_application = JobApplication.create_for(applicant:, offer: @job_offer,
                                                 application_date: @clock_repository.current_date)
    @job_application_repository.save(@job_application)
    notify_offerer(@job_application)
  end

  def email_has_applied_to?(email:, offer:)
    @job_application_repository.exists_for?(email:, job_offer: offer)
  end

  def get_job_applicants(offer_id:, user:)
    job_offer = find_owned_offer(offer_id:, user:)
    @job_application_repository.get_applicants_for(job_offer:)
  end

  def find_offer_for_edit(offer_id:, user:)
    find_owned_offer(offer_id:, user:)
  end

  def find_offer_for_apply(offer_id:)
    find_offer(offer_id)
  end

  private

  def find_offer(offer_id)
    @job_offer_repository.find(offer_id)
  rescue Sequel::NoMatchingRow
    raise InexistentOfferError
  end

  def find_owned_offer(offer_id:, user:)
    job_offer = find_offer(offer_id)
    raise UnauthorizedOfferAccessError unless job_offer.owned_by?(user)

    job_offer
  end

  # NOTE: calling the framework's mailer directly here breaks hexagonal architecture
  # (the application layer shouldn't depend on infrastructure/framework code). Left as-is
  # per course guidance so JobBoard specs can stub the real mailer without an extra adapter.
  def notify_offerer(job_application)
    JobVacancy::App.deliver(:notification, :contact_info_email, job_application)
  end
end
