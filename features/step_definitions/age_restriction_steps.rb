Given('only a {string} offer exists in the offers list') do |job_title|
  @job_offer = JobOffer.new(title: job_title, location: 'a nice job', description: 'a nice job')
  @job_offer.owner = UserRepository.new.first
  @job_offer.is_active = true
  JobOfferRepository.new.save @job_offer
end

Given('today is {string}') do |date|
  page.driver.post '/date', 'date' => date
  raise "date endpoint returned #{page.driver.response.status}" unless page.driver.response.status == 200
end

Then('I should receive an age restriction error message') do
  page.should have_content(AgeRestrictionApplicationError.new.message)
end
