require 'integration_spec_helper'

describe JobApplicationRepository do
  let(:repository) { described_class.new }

  let(:owner) do
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserRepository.new.save(user)
    user
  end

  let(:job_offer) do
    offer = JobOffer.new(title: 'a title', user_id: owner.id)
    JobOfferRepository.new.save(offer)
    offer
  end

  let(:other_job_offer) do
    offer = JobOffer.new(title: 'another title', user_id: owner.id)
    JobOfferRepository.new.save(offer)
    offer
  end

  describe 'save' do
    it 'should persist a job application' do
      application = JobApplication.create_for(email: 'joe@doe.com', offer: job_offer, applicant_name: 'Juan',
                                              applicant_surname: 'Perez', applicant_birth_date: '20/04/1998')
      repository.save(application)
      expect(application.id).not_to be nil
    end
  end

  describe 'Existing offer' do
    before(:each) do
      application = JobApplication.create_for(email: 'joe@doe.com', offer: job_offer, applicant_name: 'Juan',
                                              applicant_surname: 'Perez', applicant_birth_date: '20/04/1998')
      repository.save(application)
    end

    it 'should be true when the email already applied to that offer' do
      expect(repository.exists_for?(job_offer:, email: 'joe@doe.com')).to eq true
    end

    it 'should be true regardless of email caising' do
      expect(repository.exists_for?(job_offer:, email: 'JOE@DOE.com')).to eq true
    end

    it 'should be false for a different offer with the same email' do
      expect(repository.exists_for?(email: 'applicant@test.com', job_offer: other_job_offer)).to be false
    end

    it 'should be false when the email never applied' do
      expect(repository.exists_for?(email: 'someone-else@test.com', job_offer:)).to be false
    end
  end
end
