@AGAP-J15
Feature: AGAP-J15 PRE-SEAT and BDAT questionnaires create the Product Charter
  As a product owner starting a new product
  I want AGAP to ask me the right questions in plain language
  So that design starts from agreed scope, data, rates and SLAs

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"

  @mvp0
  Scenario: AGAP-J15-S1 A new-build PRE-SEAT creates Product Charter v1 and seeds intake
    When I start a new product "payments-demo" from the dashboard
    And I answer the PRE-SEAT questions:
      | question           | answer              |
      | project type       | new build           |
      | domain             | payments            |
      | data               | new, class internal |
      | expected peak rate | 200 requests/second |
    And I leave the questionnaire and come back later
    Then my answers are still there and the progress shows "4 of 4 mandatory answered"
    When I submit the questionnaire
    Then the product "payments-demo" has Product Charter version "1.0.0"
    And the charter shows the target "200 requests/second peak" in plain language
    And the intake page of "payments-demo" is unlocked

  @mvp1
  Scenario: AGAP-J15-S2 A migration with a consumed dependency triggers impact questions on rate and SLA
    Given I am answering PRE-SEAT for product "loans-modern"
    When I answer "project type" with "migration from legacy loans system"
    And I add the consumed dependency "core-banking customer API"
    Then I am asked "What is the peak rate you expect to call core-banking customer API?"
    And I am asked "What latency p95 does your use case need from core-banking customer API?"
    And I am asked "What is the cut-over window for the migration?"
    And every new question shows a "why we ask" line naming the dependency
    And I cannot submit until the cut-over window is answered

  @mvp1
  Scenario: AGAP-J15-S3 The BDAT questionnaire produces a draft baseline and target with open items flagged
    Given product "loans-modern" has an approved Product Charter
    When I complete the BDAT questionnaire and answer "I don't know yet" to "data retention period"
    Then a draft BDAT model with business, data, application and technology views is shown
    And an open item "data retention period" is on the product backlog
    And the design step stays locked until an architect reviews the BDAT draft
