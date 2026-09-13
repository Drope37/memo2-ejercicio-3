require 'date'

class ClockRepository < BaseRepository
  self.table_name = :clock

  def initialize
    super
    dataset.insert(current_date: Date.today) if dataset.empty?
  end

  def current_date
    row = dataset.first
    return reseed(Date.today) if row.nil?

    row[:current_date]
  end
end
