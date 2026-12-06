@mvp0 @AGAP-J3
Feature: AGAP-J3 Approver approves a design and AGAP writes a checkpoint
  As an approver
  I want to review the design with its evidence and approve it in the console
  So that the increment is built, tested and checkpointed with a verified approval

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And feature "AGAP-F-1" in product "payments-demo" is waiting for "design-review"

  Scenario: AGAP-J3-S1 Approver approves and a checkpoint is written
    Given I sign in to the AGAP console through Keycloak as "approver.user" with role "approver"
    When I open the approval for "AGAP-F-1" and approve it with the comment "ok for sandbox"
    Then the console confirms the approval was accepted
    And the workflow builds the scaffold and runs its tests
    And the product timeline shows checkpoint "C1" containing feature "AGAP-F-1"
    And the checkpoint records the approver "approver.user" with evidence type "console-sso" and verified "true"

  Scenario: AGAP-J3-S2 A business analyst cannot approve
    Given I sign in to the AGAP console through Keycloak as "ba.user" with role "ba"
    When I try to approve "AGAP-F-1"
    Then the console shows "not allowed to approve"
    And the workflow is still waiting for "design-review"

  Scenario: AGAP-J3-S3 Rejection halts the increment without a checkpoint
    Given I sign in to the AGAP console through Keycloak as "approver.user" with role "approver"
    When I reject the approval for "AGAP-F-1" with the comment "wrong bounded context"
    Then the workflow status is "HALTED"
    And no new checkpoint is written for product "payments-demo"
