require 'integration_spec_helper'
require_relative '../../../app/repositories/clock_repository'

describe ClockRepository, :integration do
  it 'The current date is today by default' do
    repo = described_class.new
    expect(repo.current_date).to eq(Date.today)
  end

  it 'Set changes the current date' do
    repo = described_class.new
    new_date = Date.new(2020, 5, 2)
    repo.set(new_date)
    expect(repo.current_date).to eq(new_date)
  end
end
