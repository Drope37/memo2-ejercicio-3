require 'spec_helper'
require_relative '../../models/job_application_system'
require_relative '../../app/repositories/doubles/job_offer_double_repository'
require_relative '../../app/repositories/doubles/user_double_repository'
require_relative '../../app/repositories/doubles/job_application_double_repository'
require_relative '../../app/repositories/doubles/clock_double_repository'

describe JobApplicationSystem do
  let(:clock_repository) { ClockDoubleRepository.new }

  let(:job_application_system) do
    described_class.new(job_offer_repository: JobOfferDoubleRepository.new,
                        job_application_repository: JobApplicationDoubleRepository.new,
                        clock_repository:)
  end

  let(:owner) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserDoubleRepository.new.save(user)
    user.id = 1
    user
  end

  let(:job_offer) do
    offer = JobOffer.new(title: 'a title', user_id: owner.id)
    JobOfferDoubleRepository.new.save(offer)
    offer
  end

  def other_job_offer
    offer = JobOffer.new(title: 'another title', user_id: owner.id)
    JobOfferDoubleRepository.new.save(offer)
    offer
  end

  describe 'valid?' do
    before(:each) do
      allow_any_instance_of(JobApplication).to receive(:process)
    end

    let(:applicant_params) do
      { email: 'juan@perez.com', offer_id: job_offer.id, applicant_name: 'juan', applicant_surname: 'perez',
        applicant_birth_date: '21/10/1998' }
    end

    it 'I can apply to a job' do
      job_application_system.apply_to_offer(**applicant_params)
      expect(job_application_system.email_has_applied_to?(email: 'juan@perez.com', offer: job_offer)).to eq true
    end

    it 'raises/rejects when the email already applied to that offer' do
      job_application_system.apply_to_offer(**applicant_params)
      expect do
        job_application_system.apply_to_offer(**applicant_params)
      end.to raise_error(DuplicatedApplicationError)
    end

    it 'does not persist an invalid application' do
      expect do
        job_application_system.apply_to_offer(email: 'juan@perez.com', offer_id: job_offer.id, applicant_name: '',
                                              applicant_surname: 'perez', applicant_birth_date: '21/10/1998')
      end.to raise_error(ActiveModel::ValidationError)

      expect(job_application_system.email_has_applied_to?(email: 'juan@perez.com', offer: job_offer)).to eq false
    end

    it 'returns false when the email never applied' do
      expect(job_application_system.email_has_applied_to?(email: 'nunca@aplico.com', offer: job_offer)).to eq false
    end

    it 'allows applying to a different offer with the same email' do
      job_application_system.apply_to_offer(**applicant_params)
      applicant_params[:offer_id] = other_job_offer.id
      expect do
        job_application_system.apply_to_offer(**applicant_params)
      end.not_to raise_error
    end

    it 'should raise an error when a minor applies to a job' do
      applicant_params[:applicant_birth_date] = '10/10/2025'
      clock_repository.set(Date.new(2026, 11, 13))
      expect do
        job_application_system.apply_to_offer(**applicant_params)
      end.to raise_error(AgeRestrictionApplicationError)
    end
  end
end
