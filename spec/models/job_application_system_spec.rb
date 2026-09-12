require 'spec_helper'
require_relative '../../models/job_application_system'
require_relative '../../app/repositories/doubles/job_offer_double_repository'
require_relative '../../app/repositories/doubles/user_double_repository'
require_relative '../../app/repositories/doubles/job_application_double_repository'

describe JobApplicationSystem do
  let(:job_application_system) do
    described_class.new(job_offer_repository: JobOfferDoubleRepository.new,
                        job_application_repository: JobApplicationDoubleRepository.new)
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

  let(:other_job_offer) do
    offer = JobOffer.new(title: 'another title', user_id: owner.id)
    JobOfferDoubleRepository.new.save(offer)
    offer
  end

  describe 'valid?' do
    it 'I can apply to a job' do
      allow_any_instance_of(JobApplication).to receive(:process)

      job_application_system.apply_to_offer(email: 'juan@perez.com', offer: job_offer,
                                            applicant_name: 'juan', applicant_surname: 'perez',
                                            applicant_birth_date: '21/10/1998')
      expect(job_application_system.email_has_applied_to?(email: 'juan@perez.com', offer: job_offer)).to eq true
    end
  end
end
