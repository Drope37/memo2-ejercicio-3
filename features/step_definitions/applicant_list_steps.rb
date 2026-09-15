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

Given('someone applied with the email {string}') do |_string|
  pending # Write code here that turns the phrase above into concrete actions
end

Then('I see the applicant with email {string}') do |_string|
  pending # Write code here that turns the phrase above into concrete actions
end
