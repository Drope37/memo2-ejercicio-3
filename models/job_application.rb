class JobApplication
  include ActiveModel::Validations

  attr_accessor :applicant_email, :job_offer, :name

  validates :applicant_email, :job_offer, :name, presence: true

  def initialize(email, offer, name)
    @applicant_email = email
    @job_offer = offer
    @name = name
    validate!
  end

  def self.create_for(email, offer, name)
    JobApplication.new(email, offer, name)
  end

  def process
    JobVacancy::App.deliver(:notification, :contact_info_email, self)
  end
end
