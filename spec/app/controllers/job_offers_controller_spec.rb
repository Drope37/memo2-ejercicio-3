require 'integration_spec_helper'

describe 'JobOffersController' do
  let(:current_user) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  let(:current_job_offer) do
    jo = JobOffer.new(title: 'a title', user_id: current_user.id)
    JobOfferRepository.new.save(jo)
    jo
  end

  let(:signed_in_session) { { 'rack.session' => { 'current_user' => current_user.id } } }

  describe 'get :new' do
    it 'should response ok and render job_offers/new' do
      get '/job_offers/new', {}, signed_in_session
      expect(last_response).to be_ok
    end

    it 'should render job_offers/new' do
      expect_any_instance_of(JobVacancy::App).to receive(:render).with('job_offers/new')
      get '/job_offers/new', {}, signed_in_session
    end
  end

  describe 'get :apply:id' do
    before :each do
      get '/'
    end

    it 'should return applicant_name' do
      get "/job_offers/apply/#{current_job_offer.id}"
      expect(last_response.body).to include('job_application_form[applicant_name]')
    end

    it 'should return applicant_surname' do
      get "/job_offers/apply/#{current_job_offer.id}"
      expect(last_response.body).to include('job_application_form[applicant_surname]')
    end

    it 'should return applicant_birth_date' do
      get "/job_offers/apply/#{current_job_offer.id}"
      expect(last_response.body).to include('job_application_form[applicant_birth_date]')
    end
  end
end
