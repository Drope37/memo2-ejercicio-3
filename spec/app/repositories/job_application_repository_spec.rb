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

  let(:valid_attrs) do
    { applicant: Applicant.new(email: 'joe@doe.com', name: 'Juan', surname: 'Perez', birth_date: '1998-04-20'),
      offer: job_offer, application_date: Date.new(2026, 9, 13) }
  end

  describe 'save' do
    it 'should persist a job application' do
      application = JobApplication.create_for(**valid_attrs)
      repository.save(application)
      expect(application.id).not_to be nil
    end
  end

  describe 'Existing offer' do
    before(:each) do
      application = JobApplication.create_for(**valid_attrs)
      repository.save(application)
    end

    it 'should be true when the email already applied to that offer' do
      expect(repository.exists_for?(job_offer:, email: 'joe@doe.com')).to eq true
    end

    it 'should be false for a different offer with the same email' do
      expect(repository.exists_for?(email: 'applicant@test.com', job_offer: other_job_offer)).to be false
    end

    it 'should be false when the email never applied' do
      expect(repository.exists_for?(email: 'someone-else@test.com', job_offer:)).to be false
    end
  end

  describe 'get_applicants_for' do
    it 'should return an empty array when the offer has no applicants' do
      expect(repository.get_applicants_for(job_offer:)).to eq []
    end

    context 'when other offers also have applicants' do
      before(:each) do
        repository.save(JobApplication.create_for(**valid_attrs))
        repository.save(JobApplication.create_for(**valid_attrs.merge(offer: other_job_offer)))
      end

      it 'should return only the applicants of that offer' do
        applicants = repository.get_applicants_for(job_offer:)
        expect(applicants.map(&:applicant_email)).to eq(['joe@doe.com'])
      end
    end

    context 'when there is a historical applicant that would fail current validation rules' do
      before(:each) do
        repository.send(:dataset).insert(
          applicant_name: 'Kid', applicant_surname: 'Perez', applicant_email: 'kid@test.com',
          applicant_birth_date: Date.new(2015, 1, 1), job_offer_id: job_offer.id,
          created_on: Date.new(2016, 1, 1), updated_on: Date.new(2016, 1, 1)
        )
      end

      it 'should include it in the results without raising' do
        emails = repository.get_applicants_for(job_offer:).map(&:applicant_email)
        expect(emails).to include('kid@test.com')
      end
    end
  end

  describe 'deleting the job offer' do
    it 'should delete its job applications too' do
      application = JobApplication.create_for(**valid_attrs)
      repository.save(application)

      JobOfferRepository.new.destroy(job_offer)

      expect(repository.get_applicants_for(job_offer:)).to eq []
    end
  end
end
