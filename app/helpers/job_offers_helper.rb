# Helper methods defined here can be accessed in any controller or view in the application

JobVacancy::App.helpers do
  def job_offer_params
    params[:job_offer_form].to_h.symbolize_keys
  end

  def applicant_email
    params[:job_application_form][:applicant_email]
  end

  def applicant_name
    params[:job_application_form][:applicant_name]
  end

  def applicant_surname
    params[:job_application_form][:applicant_surname]
  end

  def applicant_birth_date
    params[:job_application_form][:applicant_birth_date]
  end

  def render_apply_form(offer_id)
    @job_offer = JobOfferForm.from(build_job_board.find_offer_for_apply(offer_id:))
    @job_application = JobApplicationForm.new
    render 'job_offers/apply'
  end

  def build_job_board
    JobBoard.new(job_offer_repository: JobOfferRepository.new,
                 job_application_repository: JobApplicationRepository.new,
                 clock_repository: ClockRepository.new)
  end
end
