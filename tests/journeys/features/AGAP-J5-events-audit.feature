@mvp0 @AGAP-J5
Feature: AGAP-J5 Checkpoints and rollbacks are published as events and audited
  As an auditor
  I want every checkpoint and rollback published as a CloudEvent and recorded in the audit log
  So that other contexts can react and I can prove what happened

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"

  Scenario: AGAP-J5-S1 Checkpoint and rollback events reach the audit consumer exactly once
    Given product "payments-demo" went through checkpoint "C1", checkpoint "C2" and a rollback to "C1"
    When I sign in to the AGAP console through Keycloak as "auditor.user" with role "auditor"
    And I open the audit log of product "payments-demo"
    Then I see the events "agap.increment.checkpointed" for "C1", "agap.increment.checkpointed" for "C2" and "agap.increment.rolledback" to "C1" in that order
    And each event appears once even after the audit consumer is restarted
