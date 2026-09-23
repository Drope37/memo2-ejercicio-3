class Applicant
  attr_accessor :email, :name, :surname, :birth_date

  BIRTH_DATE_FORMAT = '%Y-%m-%d'.freeze

  def initialize(email:, name:, surname:, birth_date:)
    @email = email.to_s.downcase
    @name = name
    @surname = surname
    @birth_date = birth_date
  end

  def parsed_birth_date
    Date.strptime(birth_date, BIRTH_DATE_FORMAT)
  end

  def minor?(as_of:)
    return false if birth_date.blank?

    born_on = parsed_birth_date
    return false if born_on > as_of

    age(as_of:) < 18
  end

  def age(as_of:)
    years = as_of.year - parsed_birth_date.year
    years -= 1 if as_of < parsed_birth_date.next_year(years)
    years
  end
end
