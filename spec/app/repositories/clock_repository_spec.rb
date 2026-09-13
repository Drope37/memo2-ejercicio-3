require 'integration_spec_helper'
require_relative '../../../app/repositories/clock_repository'

describe ClockRepository, :integration do
  it 'The current date is today by default' do
    repo = described_class.new
    expect(repo.current_date).to eq(Date.today)
  end
end
