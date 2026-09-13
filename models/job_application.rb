class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_email, :job_offer, :applicant_name, :applicant_surname, :applicant_birth_date,
                :application_date, :id, :job_offer_id, :created_on, :updated_on

  validates :applicant_email, :job_offer, :applicant_name, :applicant_surname, :applicant_birth_date, presence: true
  validate :minor?
  validate :applicant_birth_date_cant_be_in_the_future

  def initialize(applicant:, offer:, application_date:)
    @applicant_email = applicant.email
    @job_offer = offer
    @job_offer_id = offer&.id
    @applicant_name = applicant.name
    @applicant_surname = applicant.surname
    @applicant_birth_date = applicant.birth_date
    @application_date = application_date
    validate!
  end

  def self.create_for(applicant:, offer:, application_date:)
    JobApplication.new(applicant:, offer:, application_date:)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end

  private

  def applicant_birth_date_cant_be_in_the_future
    return if applicant_birth_date.blank?

    parsed_date = Date.strptime(applicant_birth_date, '%d/%m/%Y')
    parsed_application_date = Date.strptime(application_date, '%d/%m/%Y')
    errors.add(:applicant_birth_date, "can't be in the future") if parsed_date > parsed_application_date
  rescue ArgumentError
    errors.add(:applicant_birth_date, 'must be a valid date')
  end

  def minor?
    return if applicant_birth_date.blank?

    birth_date = Date.strptime(applicant_birth_date, '%d/%m/%Y')
    applied_at = Date.strptime(application_date, '%d/%m/%Y')
    return if birth_date > applied_at

    add_age_error unless age(birth_date, applied_at) >= 18
  rescue ArgumentError
    errors.add(:applicant_birth_date, 'must be a valid date')
  end

  def add_age_error
    errors.add(:applicant_birth_date, AgeRestrictionApplicationError.new.message)
  end

  def age(birth_date, application_date)
    age = application_date.year - birth_date.year
    age -= 1 if application_date < birth_date.next_year(age)
    age
  end
end
