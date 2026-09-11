require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }

  describe 'valid?' do
    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, "Applicant email can't be blank") do
        described_class.create_for(nil, job_offer, 'Juan')
      end
    end

    it 'should be invalid when applicant_name is blank' do
      check_validation(:applicant_name, "Applicant name can't be blank") do
        described_class.create_for('applicant@test.com', job_offer, nil)
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for('applicant@test.com', nil, 'Juan')
      end
    end

    it 'should be invalid when applicant_surname is blank' do
      check_validation(:applicant_surname, "Applicant surname can't be blank") do
        described_class.create_for('applicant@test.com', job_offer, 'Juan', nil, '20/04/1998')
      end
    end

    it 'should be invalid when applicant_birth_date is blank' do
      check_validation(:applicant_birth_date, "Applicant birth date can't be blank") do
        described_class.create_for('applicant@test.com', job_offer, 'Juan', 'Perez', nil)
      end
    end
  end

  describe 'create_for' do
    it 'should set applicant_email' do
      email = 'applicant@test.com'
      ja = described_class.create_for(email, job_offer, 'Juan')
      expect(ja.applicant_email).to eq(email)
    end

    it 'should set applicant_name' do
      email = 'applicant@test.com'
      name = 'Juan'
      ja = described_class.create_for(email, job_offer, name)
      expect(ja.applicant_name).to eq(name)
    end

    it 'should set birth date' do
      offer = job_offer
      birth_date = '20/05/1998'
      ja = described_class.create_for('applicant@test.com', offer, 'Juan', 'Perez', birth_date)
      expect(ja.applicant_birth_date).to eq(birth_date)
    end

    it 'should set applicant_surname' do
      email = 'applicant@test.com'
      name = 'Juan'
      surname = 'Perez'
      ja = described_class.create_for(email, job_offer, name, surname)
      expect(ja.applicant_surname).to eq(surname)
    end

    it 'should set job_offer' do
      offer = job_offer
      ja = described_class.create_for('applicant@test.com', offer, 'Juan')
      expect(ja.job_offer).to eq(offer)
    end
  end

  describe 'process' do
    it 'should deliver contact info notification' do
      ja = described_class.create_for('applicant@test.com', job_offer, 'Juan')
      expect(JobVacancy::App).to receive(:deliver).with(:notification, :contact_info_email, ja)
      ja.process
    end
  end
end
