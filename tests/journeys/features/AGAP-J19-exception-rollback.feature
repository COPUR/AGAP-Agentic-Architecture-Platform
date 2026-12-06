@mvp1 @AGAP-J19
Feature: AGAP-J19 Exceptions in the pipeline roll back to the last good checkpoint and keep best-effort work
  As a product owner
  I want failures to be undone automatically where it is safe
  So that the product is never left half-changed and useful work is not lost

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has the last green checkpoint "C3" in "test"
    And the exception-handling level of "payments-demo" is 4

  Scenario: AGAP-J19-S1 The product exception catalogue is visible
    Given I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"
    When I open the exception catalogue of "payments-demo"
    Then I see exceptions "EX-01" to "EX-10" with their detection, severity, action and the level from which AGAP acts alone

  Scenario: AGAP-J19-S2 A failing contract test after an increment rolls back automatically in Test
    When increment "AGAP-F-9" of "payments-demo" fails its contract test in "test"
    Then exception "EX-01" is raised for "AGAP-F-9"
    And within 10 minutes "test" runs checkpoint "C3" again
    And a salvage branch with the failing change and its test report is linked to the exception
    And the timeline shows the automatic rollback with the compensations in reverse order

  Scenario: AGAP-J19-S3 The same exception in Staging waits for a human
    Given product "payments-demo" has the last green checkpoint "C3" in "staging"
    When increment "AGAP-F-9" of "payments-demo" fails its smoke test in "staging"
    Then exception "EX-01" is raised for "AGAP-F-9"
    And a rollback to "C3" is waiting for approval
    And "staging" is not changed before approval
