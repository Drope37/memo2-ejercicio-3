Feature: Job Application
  In order to get a job
  As a candidate
  I want to apply to an offer

  Background:
  	Given a "Web Programmer" and a "DevOps Engineer" offers exist in the offers list
    Given I access the offer form
  
  Rule: Mandatory fields

    Scenario: AF1 - Apply with a valid data
      When I apply with first name: "Juan", surname: "Perez", with email: "applicant@test.com" and birth date: "1998-04-20"
      Then I should receive a mail with offerer info

    Scenario: AF2 - Apply with a blank field
      When I apply with first name: ""
      Then I should receive an application error message

    Scenario: AF3 - Apply with a whitespace
      When I apply with first name: " "
      Then I should receive an application error message

    Scenario: AF4 - Apply with an invalid email
      When I apply with email: "invalid-email"
      Then I should receive an application error message

    Scenario: AF5 - Apply with invalid format for birth date
      When I apply with birth date: "01-01-2020"
      Then I should receive an application error message

    Scenario: AF6 - Apply with uppercase letters in email
      When I apply with email: "APPLICANT@TEST.COM"
      Then I should receive a mail with offerer info

  Rule: Applying to job offers

    Scenario: AF7 - Apply to job offer
      When I apply
      Then I should receive a mail with offerer info

    Scenario: AF8 - Apply more than once to the same job offer with the same email
      Given I apply to the "Web Programmer" offer with the email "applicant@test.com"
      When I try to apply to the "Web Programmer" offer with the email "applicant@test.com"
      Then I should receive a duplicated application error message

    Scenario: AF9 - Apply to two different offers with the same email
      Given I apply to the "Web Programmer" offer with the email "applicant@test.com"
      When I try to apply to the "DevOps Engineer" offer with the email "applicant@test.com"
      Then I should receive a mail with offerer info

    Scenario: AF10 - Apply to the same offer with insensitive case email
      Given I apply with email: "applicant@test.com"
      When I try to apply with email: "APPLICANT@TEST.com"
      Then I should receive a duplicated application error message
