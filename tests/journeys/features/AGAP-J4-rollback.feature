@mvp0 @AGAP-J4
Feature: AGAP-J4 Add a second feature, then roll back to the previous checkpoint after HITL approval
  As an approver
  I want to remove a feature by rolling the product back to an earlier checkpoint only after approval
  So that changes can be undone safely and with evidence

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has checkpoint "C1" with feature "AGAP-F-1"
    And feature "AGAP-F-3" was added and approved, producing checkpoint "C2" with features "AGAP-F-1, AGAP-F-3"

  Scenario: AGAP-J4-S1 Rollback request waits for approval and does nothing before it
    Given I sign in to the AGAP console through Keycloak as "ba.user" with role "ba"
    When I request a rollback of product "payments-demo" in "sandbox" to checkpoint "C1"
    Then the console shows the rollback diff "remove AGAP-F-3"
    And the rollback workflow is waiting for "rollback-approval"
    And the sandbox still serves feature "AGAP-F-3"

  Scenario: AGAP-J4-S2 Approved rollback restores the previous checkpoint
    Given a rollback of product "payments-demo" in "sandbox" to checkpoint "C1" is waiting for approval
    And I sign in to the AGAP console through Keycloak as "approver.user" with role "approver"
    When I approve the rollback
    Then within 5 minutes the sandbox no longer serves feature "AGAP-F-3"
    And the sandbox still serves feature "AGAP-F-1"
    And the product's current checkpoint is "C1"
    And the timeline shows a rollback entry with approver "approver.user" and the compensations in reverse order

  Scenario: AGAP-J4-S3 Rejected rollback leaves the product unchanged
    Given a rollback of product "payments-demo" in "sandbox" to checkpoint "C1" is waiting for approval
    And I sign in to the AGAP console through Keycloak as "approver.user" with role "approver"
    When I reject the rollback with the comment "keep F-3"
    Then the product's current checkpoint is "C2"
    And the sandbox still serves feature "AGAP-F-3"
