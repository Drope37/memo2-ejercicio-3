@wip
Feature: Age restriction

  Background:
    Given only a "Web Programmer" offer exists in the offers list
    Given today is "2026-01-01"
    Given I access the offers list page

  Rule: The applicant must be at least 18 years old
    @wip
    Scenario: AR1 - Can apply if applicant is at least 18 years old
        When I apply with birth date: "1970-01-01"
        Then I should receive a mail with offerer info

    @wip
    Scenario: AR2 - Cannot apply if applicant is less than 18 years old
        When I apply with birth date: "2015-01-01"
        Then I should receive an age restriction error message