require_relative '../../errors/errors'
JobVacancy::App.controllers :job_offers do
  get :my do
    @offers = JobOfferRepository.new.find_by_owner(current_user)
    render 'job_offers/my_offers'
  end

  get :index do
    @offers = JobOfferRepository.new.all_active
    render 'job_offers/list'
  end

  get :new do
    @job_offer = JobOfferForm.new
    render 'job_offers/new'
  end

  get :latest do
    @offers = JobOfferRepository.new.all_active
    render 'job_offers/list'
  end

  get :edit, with: :offer_id do
    @jo = JobOfferRepository.new.find(params[:offer_id])
    unless @jo.owned_by?(current_user)
      flash[:error] = UnauthorizedOfferAccessError.new.message
      redirect '/job_offers/my'
    end
    @job_offer = JobOfferForm.from(@jo)
    render 'job_offers/edit'
  end

  get :apply, with: :offer_id do
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    @job_application = JobApplicationForm.new
    # TODO: validate the current user is the owner of the offer
    render 'job_offers/apply'
  end

  get :applicants, with: :offer_id do
    @job_board = JobBoard.new(job_offer_repository: JobOfferRepository.new,
                              job_application_repository: JobApplicationRepository.new,
                              clock_repository: ClockRepository.new)
    @applicants = @job_board.get_job_applicants(offer_id: params[:offer_id], user: current_user)
    render 'job_offers/applicants'
  rescue InexistentOfferError, UnauthorizedOfferAccessError => e
    flash[:error] = e.message
    redirect '/job_offers/my'
  end

  post :search do
    @offers = JobOfferRepository.new.search_by_title(params[:q])
    render 'job_offers/list'
  end

  post :apply, with: :offer_id do
    @job_board = JobBoard.new(job_offer_repository: JobOfferRepository.new,
                              job_application_repository: JobApplicationRepository.new,
                              clock_repository: ClockRepository.new)
    @job_board.apply_to_offer(email: applicant_email, offer_id: params[:offer_id], applicant_name:,
                              applicant_surname:, applicant_birth_date:)
    flash[:success] = 'Contact information sent.'
    redirect '/job_offers'
  rescue DuplicatedApplicationError, AgeRestrictionApplicationError => e
    flash.now[:error] = e.message
    render_apply_form(params[:offer_id])
  rescue ActiveModel::ValidationError => e
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render_apply_form(params[:offer_id])
  end

  post :create do
    job_offer = JobOffer.new(job_offer_params)
    job_offer.owner = current_user
    if JobOfferRepository.new.save(job_offer)
      flash[:success] = 'Offer created'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.new
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/new'
  end

  post :update, with: :offer_id do
    @job_offer = JobOffer.new(job_offer_params.merge(id: params[:offer_id]))
    @job_offer.owner = current_user

    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer updated'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    @job_offer = JobOfferForm.new
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/edit'
  end

  put :activate, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    @job_offer.activate
    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer activated'
    else
      flash.now[:error] = 'Operation failed'
    end

    redirect '/job_offers/my'
  end

  delete :destroy do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    if JobOfferRepository.new.destroy(@job_offer)
      flash[:success] = 'Offer deleted'
    else
      flash.now[:error] = 'Title is mandatory'
    end
    redirect 'job_offers/my'
  end
end
