@mvp2 @AGAP-J18
Feature: AGAP-J18 A release goes from Staging to Pilot Prod and then to common Prod
  As a change manager
  I want new releases to reach a small pilot cohort first
  So that real-user problems are caught before everyone is affected

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And release "R1" of "payments-demo" at checkpoint "C7" is running in "staging" with all gates green
    And the pilot cohort of "payments-demo" is "5% of traffic in region ae"

  Scenario: AGAP-J18-S1 Pilot first, then common Prod after the exit criteria
    Given I sign in to the AGAP console through Keycloak as "change.manager" with role "change-manager"
    When "R1" is promoted to "pilot-prod" with approvals from "change.manager" and "service.owner"
    Then "R1" serves only the pilot cohort
    And the pilot exit criteria are shown with their current values
    When the pilot exit criteria are met
    And "R1" is promoted to "prod" with approvals from "change.manager" and "product.owner"
    Then "R1" is rolled out to all traffic in steps with auto-abort enabled
    And the DORA deployment events for "pilot-prod" and "prod" are recorded with checkpoint "C7"

  Scenario: AGAP-J18-S2 An SLO breach in Pilot Prod aborts the rollout and proposes a rollback
    Given "R1" serves the pilot cohort in "pilot-prod"
    When the error rate of "R1" burns the error budget faster than the alert threshold
    Then the rollout of "R1" is aborted
    And a rollback to the previous checkpoint is proposed and waits for approval
    And common Prod was never changed
