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
  
  @wip
  Scenario: Apply with a valid info
    Given I access the offer form
    When I applied as "Juan" "perez" with email: "applicant@test.com" and birth date: "20/04/1998"    
    Then I should receive a mail with offerer info