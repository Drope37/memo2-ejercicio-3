class JobApplicationSystem
  def initialize(job_offer_repository:, job_application_repository:)
    @job_offer_repository = job_offer_repository
    @job_application_repository = job_application_repository
  end

  def apply_to_offer(email:, offer:, applicant_name:, applicant_surname:, applicant_birth_date:); end

  def email_has_applied_to?(email:, offer:); end
end
