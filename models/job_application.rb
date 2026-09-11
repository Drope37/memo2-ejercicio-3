class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_email, :job_offer, :applicant_name, :applicant_surname, :applicant_birth_date, :id,
                :job_offer_id, :created_on, :updated_on

  validates :applicant_email, :job_offer, :applicant_name, :applicant_surname, :applicant_birth_date, presence: true

  def initialize(email:, offer:, applicant_name:, applicant_surname:, applicant_birth_date:)
    @applicant_email = email
    @job_offer = offer
    @job_offer_id = offer&.id
    @applicant_name = applicant_name
    @applicant_surname = applicant_surname
    @applicant_birth_date = applicant_birth_date
    validate!
  end

  def self.create_for(email:, offer:, applicant_name:, applicant_surname:, applicant_birth_date:)
    JobApplication.new(email:, offer:, applicant_name:,
                       applicant_surname:, applicant_birth_date:)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end
end
