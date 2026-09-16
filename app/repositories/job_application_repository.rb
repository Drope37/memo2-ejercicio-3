class JobApplicationRepository < BaseRepository
  self.table_name = :job_applications
  self.model_class = 'JobApplication'

  def exists_for?(job_offer:, email:)
    dataset.where(job_offer_id: job_offer.id, applicant_email: email).any?
  end

  def get_applicants_for(job_offer:)
    dataset.where(job_offer_id: job_offer.id)
           .order(:applicant_name)
           .map { |a_record| build_application(a_record, job_offer) }
  end

  def delete_all_for(job_offer)
    dataset.where(job_offer_id: job_offer.id).delete
  end

  protected

  def changeset(application)
    {
      applicant_name: application.applicant_name,
      applicant_surname: application.applicant_surname,
      applicant_email: application.applicant_email.downcase,
      applicant_birth_date: application.parsed_birth_date,
      job_offer_id: application.job_offer.id
    }
  end

  private

  def build_application(a_record, job_offer)
    applicant = Applicant.new(email: a_record[:applicant_email], name: a_record[:applicant_name],
                              surname: a_record[:applicant_surname],
                              birth_date: a_record[:applicant_birth_date].strftime('%Y-%m-%d'))
    JobApplication.restore(id: a_record[:id], applicant:, offer: job_offer, application_date: a_record[:created_on])
  end
end
