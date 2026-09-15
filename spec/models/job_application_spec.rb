require 'spec_helper'

describe JobApplication do
  let(:job_offer) { JobOffer.new(title: 'a title') }
  let(:valid_attrs) do
    { applicant: applicant_with, offer: job_offer, application_date: Date.new(2026, 9, 13) }
  end

  def applicant_with(overrides = {})
    defaults = { email: 'applicant@test.com', name: 'Juan', surname: 'Perez', birth_date: '1998-04-20' }
    Applicant.new(**defaults.merge(overrides))
  end

  describe 'valid?' do
    it 'should be invalid when email is blank' do
      check_validation(:applicant_email, 'Applicant email must be a valid email address') do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(email: nil)))
      end
    end

    it 'should be invalid when email format is wrong' do
      check_validation(:applicant_email, 'Applicant email must be a valid email address') do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(email: 'no-es-un-email')))
      end
    end

    it 'should be invalid when email domain has no literal dot' do
      check_validation(:applicant_email, 'Applicant email must be a valid email address') do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(email: 'user@domainXcom')))
      end
    end

    it 'should be invalid when applicant_name is blank' do
      check_validation(:applicant_name, "Applicant name can't be blank") do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(name: nil)))
      end
    end

    it 'should be invalid when offer is blank' do
      check_validation(:job_offer, "Job offer can't be blank") do
        described_class.create_for(**valid_attrs.merge(offer: nil))
      end
    end

    it 'should be invalid when applicant_surname is blank' do
      check_validation(:applicant_surname, "Applicant surname can't be blank") do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(surname: nil)))
      end
    end

    it 'should be invalid when applicant_birth_date is blank' do
      check_validation(:applicant_birth_date, "Applicant birth date can't be blank") do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(birth_date: nil)))
      end
    end

    it 'should be invalid when birth date does not match YYYY-MM-DD' do
      check_validation(:applicant_birth_date, 'Applicant birth date must be in YYYY-MM-DD format') do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(birth_date: '20-04-1998')))
      end
    end

    it 'should be invalid when applicant_birth_date is in the future' do
      future_date = (valid_attrs[:application_date] + 1).strftime('%Y-%m-%d')

      check_validation(:applicant_birth_date, "Applicant birth date can't be in the future") do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(birth_date: future_date)))
      end
    end
  end

  describe 'create_for' do
    it 'should set applicant_email' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_email).to eq(valid_attrs[:applicant].email)
    end

    it 'should set applicant_name' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_name).to eq(valid_attrs[:applicant].name)
    end

    it 'should set birth date' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_birth_date).to eq(valid_attrs[:applicant].birth_date)
    end

    it 'should set applicant_surname' do
      ja = described_class.create_for(**valid_attrs)
      expect(ja.applicant_surname).to eq(valid_attrs[:applicant].surname)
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

  describe 'a_minor?' do
    it 'raises AgeRestrictionApplicationError' do
      expect do
        described_class.create_for(**valid_attrs.merge(applicant: applicant_with(birth_date: '2025-12-20')))
      end.to raise_error(AgeRestrictionApplicationError)
    end
  end
end
