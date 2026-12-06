@mvp0 @AGAP-J1
Feature: AGAP-J1 Business analyst submits a Gherkin feature and an OpenAPI file
  As a business analyst
  I want to submit a business feature with its API contract through the AGAP console
  So that AGAP can design it against the domain glossary

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And the product "payments-demo" exists with the domain glossary "payments"

  Scenario: AGAP-J1-S1 Signed-in analyst submits a valid feature
    Given I sign in to the AGAP console through Keycloak as "ba.user" with role "ba"
    When I upload the feature file "instant-transfer.feature" and the API file "transfers.openapi.yaml" to product "payments-demo"
    Then the console shows the feature "AGAP-F-1" with status "PROPOSED"
    And the feature shows 3 scenarios bound to glossary terms with 0 unknown terms
    And the API file shows 0 lint errors

  Scenario: AGAP-J1-S2 Invalid Gherkin is rejected with line numbers
    Given I sign in to the AGAP console through Keycloak as "ba.user" with role "ba"
    When I upload the feature file "broken-syntax.feature" to product "payments-demo"
    Then the console shows a parse error that names line 7
    And no feature increment is started

  Scenario: AGAP-J1-S3 Unauthenticated submission is refused
    Given I am not signed in
    When I call the intent API to submit "instant-transfer.feature" without a token
    Then the response status is 401
    And no feature increment is started
