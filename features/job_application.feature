Feature: Job Application
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
  	Given only a "Web Programmer" offer exists in the offers list

  Scenario: Apply to job offer
    Given I access the offers list page
    When I apply
    Then I should receive a mail with offerer info
  
  Scenario: Apply with a valid info
    Given I access the offer form
    When I apply as "Juan" "Perez" with email: "applicant@test.com" and birth date: "20/04/1998"
    Then I should receive a mail with offerer info

  Scenario: Apply without a name
    Given I access the offer form
    When I try to apply without a name
    Then I should receive an application error message

  Rule: Applicant cannot apply to the same job offer twice

    Scenario: Apply to the same job offer
      Given I access the offer form
      And "applicant@test.com" already applied to the job offer
      When I apply as "Juan" "Perez" with email: "applicant@test.com" and birth date: "20/04/1998"
      Then I should receive a duplicated application error message


  Rule: A minor Applicant cannot apply to the offer
    @wip
    Scenario: Trying to apply being a minor
      Given I access the offer form
      And today is "13/11/2026"
      When I apply as "Juan" "Perez" with email: "applicant@test.com" and birth date: "20/04/2019"
      Then I should receive an Age restriction error message
