NO_APPLICATIONS_MESSAGE = 'There are not applications for this offer'.freeze

Given('I access the my offers list page') do
  visit '/job_offers/my'
end

When('I see the applicants list for {string}') do |job_offer_name|
  within('tr', text: job_offer_name) do
    click_link('Applicants')
  end
end

Then('I should not see the postulant list') do
  page.should have_content(NO_APPLICATIONS_MESSAGE)
end

Given('someone applied with the email {string}') do |email|
  applicant = Applicant.new(email:, name: 'Juan', surname: 'Perez', birth_date: '1998-04-20')
  jo = JobOfferRepository.new.search_by_title('Python Developer'.freeze).first
  @job_application = JobApplication.create_for(applicant:, offer: jo,
                                               application_date: Date.new(2026, 9, 13))
  JobApplicationRepository.new.save @job_application
end

When('another offerer tries to see the applicants list for {string}') do |offer_title|
  offer = JobOfferRepository.new.search_by_title(offer_title).first

  visit '/register'
  fill_in('user[name]', with: 'Other Offerer')
  fill_in('user[email]', with: 'other-offerer@test.com')
  fill_in('user[password]', with: 'Passw0rd!')
  fill_in('user[password_confirmation]', with: 'Passw0rd!')
  click_button('Create')

  visit '/login'
  fill_in('user[email]', with: 'other-offerer@test.com')
  fill_in('user[password]', with: 'Passw0rd!')
  click_button('Login')

  visit "/job_offers/applicants/#{offer.id}"
end

Then('I see the applicant with email {string}') do |email|
  page.should have_selector('tr', text: email)
end

When('I try to see the applicants list for an inexistent offer') do
  visit '/job_offers/applicants/999999'
end

Then('I should see an unauthorized offer access message') do
  page.should have_content(UnauthorizedOfferAccessError.new.message)
end

Then('I should see an offer not found message') do
  page.should have_content(InexistentOfferError.new.message)
end
