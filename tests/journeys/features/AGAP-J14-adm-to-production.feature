@mvp2 @AGAP-J14
Feature: AGAP-J14 One full TOGAF ADM cycle from architecture vision to production and back to Phase H
  As the architecture board and the product team
  We want an architecture decision to flow into the backlog, through governed environments into production, and back as a change request
  So that AGAP closes the TOGAF-to-DORA loop with evidence at every step

  Background:
    Given the AGAP stack is running with the Keycloak realm "agap"
    And the exception handling level for domain "payments" is 4

  Scenario: AGAP-J14-S1 Vision to production with HITL at every gate and DORA metrics recorded
    Given I sign in as "arch.user" with role "architect" and start an ADM cycle "instant-payments-uplift" with the vision "real-time transfers under 10 seconds"
    And the ARB member "arb.user" approves the architecture vision
    And phases B, C and D produce target architectures that "arch.user" approves
    And phase E proposes the work package "WP-1 instant transfer API" that "arb.user" approves
    When phase F creates the roadmap and "pmo.user" approves it
    Then the backlog contains an epic for "WP-1 instant transfer API" with feature cards linked to the ADM cycle
    When the feature increments of "WP-1" are built and checkpointed
    And "approver.user" approves promotion to "integration"
    And "arch.user" and "risk.user" approve promotion to "staging"
    And "change.user" and "owner.user" approve promotion to "production" with change record "CHG-1"
    Then production runs the checkpoint of "WP-1"
    And the DORA view shows one deployment with its lead time, and the SLO "transfer-latency" is being measured
    And the traceability view links the vision, the work package, the features, the checkpoint, the change record and the production release

  Scenario: AGAP-J14-S2 An SLO breach in production returns to Phase H as a change request
    Given production runs the checkpoint of "WP-1"
    When the SLO "transfer-latency" burns 60% of its monthly error budget within 7 days
    Then a maintenance proposal "roll back WP-1 to the previous checkpoint" waits for production approval
    And a Phase H change request linked to "instant-payments-uplift" appears on the architecture board
