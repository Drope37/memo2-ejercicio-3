require 'date'

class ClockDoubleRepository
  def initialize
    @current_date = Date.today
  end

  attr_reader :current_date

  def set(date)
    @current_date = date
  end
end
