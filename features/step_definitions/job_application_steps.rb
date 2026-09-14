Given(/^only a "(.*?)" offer exists in the offers list$/) do |job_title|
  @job_offer = JobOffer.new(title: job_title, location: 'a nice job', description: 'a nice job')
  @job_offer.owner = UserRepository.new.first
  @job_offer.is_active = true

  JobOfferRepository.new.save @job_offer
end

Given(/^I access the offers list page$/) do
  visit '/job_offers'
end

Given(/^I access the offer form$/) do
  visit "/job_offers/apply/#{@job_offer.id}"
end

Given('{string} already applied to the job offer') do |email|
  applicant = Applicant.new(email:, name: 'Juan', surname: 'Perez', birth_date: '1998-04-20')
  @job_application = JobApplication.create_for(applicant:, offer: @job_offer,
                                               application_date: Date.new(2026, 9, 13))
  JobApplicationRepository.new.save @job_application
end

When(/^I apply$/) do
  click_link 'Apply'
  fill_in('job_application_form[applicant_email]', with: 'applicant@test.com')
  fill_in('job_application_form[applicant_name]', with: 'Juan')
  fill_in('job_application_form[applicant_surname]', with: 'Perez')
  fill_in('job_application_form[applicant_birth_date]', with: '1998-04-20')
  click_button('Apply')
end

When('I apply as {string} {string} with email: {string} and birth date: {string}') do |name, surname, email, date|
  fill_in('job_application_form[applicant_email]', with: email)
  fill_in('job_application_form[applicant_name]', with: name)
  fill_in('job_application_form[applicant_surname]', with: surname)
  fill_in('job_application_form[applicant_birth_date]', with: date)
  click_button('Apply')
end

When('I try to apply without a name') do
  fill_in('job_application_form[applicant_email]', with: 'applicant@test.com')
  fill_in('job_application_form[applicant_surname]', with: 'Perez')
  fill_in('job_application_form[applicant_birth_date]', with: '1998-04-20')
  click_button('Apply')
end

Then(/^I should receive a mail with offerer info$/) do
  mail_store = "#{Padrino.root}/tmp/emails"
  file = File.open("#{mail_store}/applicant@test.com", 'r')
  content = file.read
  content.include?(@job_offer.title).should be true
  content.include?(@job_offer.location).should be true
  content.include?(@job_offer.description).should be true
  content.include?(@job_offer.owner.email).should be true
  content.include?(@job_offer.owner.name).should be true
end

Then(/^I should receive an application error message$/) do
  page.should have_content(ApplicationError.new.message)
end

Then('I should receive a duplicated application error message') do
  page.should have_content(DuplicatedApplicationError.new.message)
end

And('today is {string}') do |date|
  page.driver.post '/date/', 'date' => date
end

Then(/^I should receive an Age restriction error message$/) do
  page.should have_content('You must be an adult'.freeze)
end
