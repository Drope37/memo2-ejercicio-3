Feature: Age restriction

  Background:
    Given only a "Web Programmer" offer exists in the offers list

  Rule: The applicant must be at least 18 years old

    Scenario: AR1 - Can apply if applicant is at least 18 years old
      Given today is "2028-01-01"
      And I access the offer form
      When I apply with birth date: "2010-01-01"
      Then I should receive a mail with offerer info

    Scenario: AR2 - Cannot apply if applicant is less than 18 years old
      Given today is "2020-01-01"
      And I access the offer form
      When I apply with birth date: "2005-01-01"
      Then I should receive an age restriction error message

      Scenario: AR3 - Can apply on the exact day the applicant turns 18 years old
      Given today is "2026-09-16"
      And I access the offer form
      When I apply with birth date: "2008-09-16"
      Then I should receive a mail with offerer info