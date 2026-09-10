class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_email, :job_offer, :applicant_name

  validates :applicant_email, :job_offer, :applicant_name, presence: true

  def initialize(email, offer, applicant_name)
    @applicant_email = email
    @job_offer = offer
    @applicant_name = applicant_name
    validate!
  end

  def self.create_for(email, offer, applicant_name)
    JobApplication.new(email, offer, applicant_name)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end
end
