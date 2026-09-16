class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_email, :job_offer, :applicant_name, :applicant_surname, :applicant_birth_date,
                :application_date, :id, :job_offer_id, :created_on, :updated_on

  VALID_EMAIL_REGEX = /\A[\w+\-.]+@[a-z\d-]+(\.[a-z]+)*\.[a-z]+\z/i
  VALID_DATE_REGEX = /\A\d{4}-\d{2}-\d{2}\z/

  validates :applicant_email, format: { with: VALID_EMAIL_REGEX, message: 'must be a valid email address' }
  validates :applicant_birth_date, format: { with: VALID_DATE_REGEX, message: 'must be in YYYY-MM-DD format' },
                                   allow_blank: true
  validates :job_offer, :applicant_name, :applicant_surname, :applicant_birth_date, presence: true
  validate :applicant_birth_date_cant_be_in_the_future

  def initialize(applicant:, offer:, application_date:)
    assign_attributes(applicant:, offer:, application_date:)
    validate!
    raise AgeRestrictionApplicationError if minor?
  end

  def self.create_for(applicant:, offer:, application_date:)
    JobApplication.new(applicant:, offer:, application_date:)
  end

  def self.restore(id:, applicant:, offer:, application_date:)
    application = allocate
    application.send(:assign_attributes, applicant:, offer:, application_date:)
    application.id = id
    application
  end

  # NOTE: calling the framework's mailer directly from a domain object breaks hexagonal
  # architecture (the domain shouldn't depend on infrastructure/framework code). Left as-is
  # per course guidance so JobBoard specs can stub the real mailer without an extra adapter.
  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end

  BIRTH_DATE_FORMAT = '%Y-%m-%d'.freeze

  def parsed_birth_date
    Date.strptime(applicant_birth_date, BIRTH_DATE_FORMAT)
  end

  def minor?
    return false if applicant_birth_date.blank?

    birth_date = parsed_birth_date
    return false if birth_date > application_date

    age(birth_date, application_date) < 18
  end

  private

  def assign_attributes(applicant:, offer:, application_date:)
    @applicant_email = applicant.email
    @job_offer = offer
    @job_offer_id = offer&.id
    @applicant_name = applicant.name
    @applicant_surname = applicant.surname
    @applicant_birth_date = applicant.birth_date
    @application_date = application_date
  end

  def applicant_birth_date_cant_be_in_the_future
    return if applicant_birth_date.blank?

    parsed_date = parsed_birth_date
    errors.add(:applicant_birth_date, "can't be in the future") if parsed_date > application_date
  rescue ArgumentError
    errors.add(:applicant_birth_date, 'must be a valid date')
  end

  def age(birth_date, application_date)
    age = application_date.year - birth_date.year
    age -= 1 if application_date < birth_date.next_year(age)
    age
  end
end
