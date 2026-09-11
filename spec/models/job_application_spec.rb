require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }

  let(:valid_attrs) do
    { email: 'applicant@test.com', offer: job_offer, applicant_name: 'Juan',
      applicant_surname: 'Perez', applicant_birth_date: '20/04/1998' }
  end

  describe 'valid?' do
    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, "Applicant email can't be blank") do
        described_class.create_for(**valid_attrs.merge(email: nil))
      end
    end

    it 'should be invalid when applicant_name is blank' do
      check_validation(:applicant_name, "Applicant name can't be blank") do
        described_class.create_for(**valid_attrs.merge(applicant_name: nil))
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for(**valid_attrs.merge(offer: nil))
      end
    end

    it 'should be invalid when applicant_surname is blank' do
      check_validation(:applicant_surname, "Applicant surname can't be blank") do
        described_class.create_for(**valid_attrs.merge(applicant_surname: nil))
      end
    end

    it 'should be invalid when applicant_birth_date is blank' do
      check_validation(:applicant_birth_date, "Applicant birth date can't be blank") do
        described_class.create_for(**valid_attrs.merge(applicant_birth_date: nil))
      end
    end

    it 'should be invalid when applicant_birth_date is in the future' do
      future_date = (Date.today + 1).strftime('%d/%m/%Y')

      check_validation(:applicant_birth_date, "Applicant birth date can't be in the future") do
        described_class.create_for(**valid_attrs.merge(applicant_birth_date: future_date))
      end
    end
  end

  describe 'create_for' do
    it 'should set applicant_email' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_email).to eq(valid_attrs[:email])
    end

    it 'should set applicant_name' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_name).to eq(valid_attrs[:applicant_name])
    end

    it 'should set birth date' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_birth_date).to eq(valid_attrs[:applicant_birth_date])
    end

    it 'should set applicant_surname' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_surname).to eq(valid_attrs[:applicant_surname])
    end

    it 'should set job_offer' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.job_offer).to eq(valid_attrs[:offer])
    end
  end

  describe 'process' do
    it 'should deliver contact info notification' do
      ja = described_class.create_for(**valid_attrs)
      expect(JobVacancy::App).to receive(:deliver).with(:notification, :contact_info_email, ja)
      ja.process
    end
  end
end
