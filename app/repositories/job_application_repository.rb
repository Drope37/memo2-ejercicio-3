class JobApplicationRepository < BaseRepository
  self.table_name = :job_applications
  self.model_class = 'Jobapplication'

  protected

  def changeset(application)
    {
      applicant_name: application.applicant_name,
      applicant_surname: application.applicant_surname,
      applicant_email: application.applicant_email,
      applicant_birth_date: application.applicant_birth_date,
      job_offer_id: application.job_offer_id
    }
  end
end
