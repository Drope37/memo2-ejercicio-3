require 'spec_helper'
require_relative '../../models/job_board'
require_relative '../doubles/job_offer_double_repository'
require_relative '../doubles/user_double_repository'
require_relative '../doubles/job_application_double_repository'
require_relative '../doubles/clock_double_repository'

describe JobBoard do
  let(:clock_repository) { ClockDoubleRepository.new }

  let(:job_board) do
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

  def other_owner
    user = User.new(name: 'Joe', email: 'joe@doe.com', crypted_password: 'secure_pwd')
    UserDoubleRepository.new.save(user)
    user.id = 2
    user
  end

  describe 'valid?' do
    before(:each) do
      allow(JobVacancy::App).to receive(:deliver)
    end

    let(:applicant_params) do
      { email: 'juan@perez.com', offer_id: job_offer.id, applicant_name: 'juan', applicant_surname: 'perez',
        applicant_birth_date: '1998-10-21' }
    end

    it 'I can apply to a job' do
      job_board.apply_to_offer(**applicant_params)
      expect(job_board.already_applied?(email: 'juan@perez.com', offer: job_offer)).to eq true
    end

    it 'notifies the offerer with the applicant contact info' do
      expect(JobVacancy::App).to receive(:deliver)
        .with(:notification, :contact_info_email, having_attributes(applicant_email: 'juan@perez.com'))
      job_board.apply_to_offer(**applicant_params)
    end

    it 'raises/rejects when the email already applied to that offer' do
      job_board.apply_to_offer(**applicant_params)
      expect do
        job_board.apply_to_offer(**applicant_params)
      end.to raise_error(DuplicatedApplicationError)
    end

    it 'does not persist an invalid application' do
      expect do
        job_board.apply_to_offer(email: 'juan@perez.com', offer_id: job_offer.id, applicant_name: '',
                                 applicant_surname: 'perez', applicant_birth_date: '1998-10-21')
      end.to raise_error(ActiveModel::ValidationError)

      expect(job_board.already_applied?(email: 'juan@perez.com', offer: job_offer)).to eq false
    end

    it 'returns false when the email never applied' do
      expect(job_board.already_applied?(email: 'nunca@aplico.com', offer: job_offer)).to eq false
    end

    it 'allows applying to a different offer with the same email' do
      job_board.apply_to_offer(**applicant_params)
      applicant_params[:offer_id] = other_job_offer.id
      expect do
        job_board.apply_to_offer(**applicant_params)
      end.not_to raise_error
    end

    it 'should raise an error when a minor applies to a job' do
      applicant_params[:applicant_birth_date] = '2025-10-10'
      clock_repository.set(Date.new(2026, 11, 13))
      expect do
        job_board.apply_to_offer(**applicant_params)
      end.to raise_error(AgeRestrictionApplicationError)
    end

    it 'should receive an empty list if there are not any applicants for a job' do
      expect(job_board.get_job_applicants(offer_id: job_offer.id, user: owner)).to eq []
    end

    it 'should receive a list with the applicant who applied for the job' do
      job_board.apply_to_offer(**applicant_params)
      applicants = job_board.get_job_applicants(offer_id: job_offer.id, user: owner)
      expect(applicants.map(&:applicant_email)).to eq(['juan@perez.com'])
    end

    it 'should receive a list of the applicants who actually applied for the job' do
      job_board.apply_to_offer(**applicant_params)
      job_board.apply_to_offer(email: 'jose@nandez.com', offer_id: job_offer.id, applicant_name: 'jose',
                               applicant_surname: 'nandez', applicant_birth_date: '2000-10-21')
      applicants = job_board.get_job_applicants(offer_id: job_offer.id, user: owner)
      expect(applicants.map(&:applicant_email)).to eq(%w[juan@perez.com jose@nandez.com])
    end

    it 'Should receive an error if i try to get the applicants list of an inexistent offer' do
      expect do
        job_board.get_job_applicants(offer_id: 99, user: owner)
      end.to raise_error(InexistentOfferError)
    end

    it 'Should receive an error if i try to get the applicants list of another owner' do
      job_board.apply_to_offer(**applicant_params)
      expect do
        job_board.get_job_applicants(offer_id: job_offer.id, user: other_owner)
      end.to raise_error(UnauthorizedOfferAccessError)
    end
  end

  describe 'find_offer_for_edit' do
    it 'returns the offer when the current user is its owner' do
      expect(job_board.find_offer_for_edit(offer_id: job_offer.id, user: owner)).to eq(job_offer)
    end

    it 'raises an error when the current user is not the owner' do
      expect do
        job_board.find_offer_for_edit(offer_id: job_offer.id, user: other_owner)
      end.to raise_error(UnauthorizedOfferAccessError)
    end

    it 'raises an error when the offer does not exist' do
      expect do
        job_board.find_offer_for_edit(offer_id: 99, user: owner)
      end.to raise_error(InexistentOfferError)
    end
  end

  describe 'find_offer_for_apply' do
    it 'returns the offer regardless of who is asking' do
      expect(job_board.find_offer_for_apply(offer_id: job_offer.id)).to eq(job_offer)
    end

    it 'raises an error when the offer does not exist' do
      expect do
        job_board.find_offer_for_apply(offer_id: 99)
      end.to raise_error(InexistentOfferError)
    end
  end

  describe 'remove_offer' do
    before(:each) do
      allow(JobVacancy::App).to receive(:deliver)
    end

    it 'removes the offer when the current user is its owner' do
      job_board.remove_offer(offer_id: job_offer.id, user: owner)
      expect do
        job_board.find_offer_for_apply(offer_id: job_offer.id)
      end.to raise_error(InexistentOfferError)
    end

    it 'also removes the applications submitted to that offer' do
      job_board.apply_to_offer(email: 'juan@perez.com', offer_id: job_offer.id, applicant_name: 'juan',
                               applicant_surname: 'perez', applicant_birth_date: '1998-10-21')
      job_board.remove_offer(offer_id: job_offer.id, user: owner)
      remaining = JobApplicationDoubleRepository.storage.select { |a| a.job_offer_id == job_offer.id }
      expect(remaining).to be_empty
    end

    it 'raises an error when the current user is not the owner' do
      expect do
        job_board.remove_offer(offer_id: job_offer.id, user: other_owner)
      end.to raise_error(UnauthorizedOfferAccessError)
    end

    it 'raises an error when the offer does not exist' do
      expect do
        job_board.remove_offer(offer_id: 99, user: owner)
      end.to raise_error(InexistentOfferError)
    end
  end
end
