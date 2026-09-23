require 'spec_helper'

describe Applicant do
  def build_applicant(overrides = {})
    defaults = { email: 'juan@test.com', name: 'Juan', surname: 'Perez', birth_date: '1998-04-20' }
    described_class.new(**defaults.merge(overrides))
  end

  it 'should keep an already lowercase email' do
    applicant = build_applicant
    expect(applicant.email).to eq('juan@test.com')
  end

  it 'should downcase the email' do
    applicant = build_applicant(email: 'JUAN@TEST.COM')
    expect(applicant.email).to eq('juan@test.com')
  end

  it 'should set the applicant name correctly' do
    applicant = build_applicant
    expect(applicant.name).to eq('Juan')
  end

  it 'should set the applicant surname correctly' do
    applicant = build_applicant
    expect(applicant.surname).to eq('Perez')
  end

  it 'should set the applicant birth date correctly' do
    applicant = build_applicant
    expect(applicant.birth_date).to eq('1998-04-20')
  end

  describe '#age' do
    it 'returns 18 on the exact day the applicant turns 18' do
      applicant = build_applicant(birth_date: '2008-09-16')
      expect(applicant.age(as_of: Date.new(2026, 9, 16))).to eq(18)
    end

    it 'returns 17 the day before the applicant turns 18' do
      applicant = build_applicant(birth_date: '2008-09-16')
      expect(applicant.age(as_of: Date.new(2026, 9, 15))).to eq(17)
    end
  end

  describe '#minor?' do
    it 'is not a minor on the exact day they turn 18' do
      applicant = build_applicant(birth_date: '2008-09-16')
      expect(applicant.minor?(as_of: Date.new(2026, 9, 16))).to eq(false)
    end

    it 'is a minor the day before turning 18' do
      applicant = build_applicant(birth_date: '2008-09-16')
      expect(applicant.minor?(as_of: Date.new(2026, 9, 15))).to eq(true)
    end

    it 'is not a minor the day after turning 18' do
      applicant = build_applicant(birth_date: '2008-09-16')
      expect(applicant.minor?(as_of: Date.new(2026, 9, 17))).to eq(false)
    end
  end
end
