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
end
