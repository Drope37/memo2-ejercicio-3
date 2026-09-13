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

  def set(date)
    return reseed(date) if dataset.empty?

    dataset.update(current_date: date)
  end

  def delete_all
    dataset.delete
  end

  private

  def reseed(date)
    dataset.insert(current_date: date)
    date
  end
end
