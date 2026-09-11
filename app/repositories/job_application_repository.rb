class JobApplicationRepository < BaseRepository
  self.table_name = :job_applications
  self.model_class = 'JobApplication'

  def exists_for?(job_offer:, email:)
    dataset.where(job_offer_id: job_offer.id, applicant_email: email.downcase).any?
  end

  protected

  def changeset(application)
    {
      applicant_name: application.applicant_name,
      applicant_surname: application.applicant_surname,
      applicant_email: application.applicant_email.downcase,
      applicant_birth_date: Date.strptime(application.applicant_birth_date, '%d/%m/%Y'),
      job_offer_id: application.job_offer.id
    }
  end
end
