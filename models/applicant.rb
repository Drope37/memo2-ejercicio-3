class Applicant
  attr_accessor :email, :name, :surname, :birth_date

  def initialize(email:, name:, surname:, birth_date:)
    @email = email.to_s.downcase
    @name = name
    @surname = surname
    @birth_date = birth_date
  end
end
