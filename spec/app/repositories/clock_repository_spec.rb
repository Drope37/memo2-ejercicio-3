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

  it 'A new instance gets the date set by another instance' do
    repo_a = described_class.new
    repo_a.set(Date.new(2020, 5, 2))

    repo_b = described_class.new

    expect(repo_b.current_date).to eq(Date.new(2020, 5, 2))
  end

  it 'If the table ended up empty, current_date reseed it instead of crashing' do
    repo = described_class.new
    repo.delete_all

    expect(repo.current_date).to eq(Date.today)
  end

  it 'If the table ends up empty, set reseed the row with the specified date' do
    repo = described_class.new
    repo.delete_all
    new_date = Date.new(2020, 5, 2)

    repo.set(new_date)

    expect(repo.current_date).to eq(new_date)
  end
end
