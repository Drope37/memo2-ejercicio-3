Feature: Applicant List to Job Offer
    As an offerer
    I want to see the applicant list for each of my offers
    To assess all candidates that applied

    Background:
        Given I am logged in as job offerer
        Given I create a new offer with "Python Developer" as the title
        Given I access the my offers list page

    Scenario: AL1 - There are no job applicants
        When I see the applicants list for "Python Developer"
        Then I should not see the postulant list

    Scenario: AL2 - There are job applicants
        Given someone applied with the email "applicant@test.com"
        And someone applied with the email "test@applicant.com"
        When I see the applicants list for "Python Developer"
        Then I see the applicant with email "applicant@test.com"
        And I see the applicant with email "test@applicant.com"

    Scenario: AL3 - The offer does not exist
        When I try to see the applicants list for an inexistent offer
        Then I should see an offer not found message

    Scenario: AL4 - Another offerer cannot see my applicants
        When another offerer tries to see the applicants list for "Python Developer"
        Then I should see an unauthorized offer access message
