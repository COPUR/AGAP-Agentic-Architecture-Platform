@mvp2 @AGAP-J13
Feature: AGAP-J13 CMDB T-1 snapshot is reconciled against EA and runtime with a drift report
  As an SRE and enterprise architect
  I want yesterday's CMDB snapshot reconciled with the EA model and live telemetry by 06:00
  So that I start the day with a trustworthy drift report

  Background:
    Given the AGAP stack is running with the Keycloak realm "agap"
    And the tenant time zone is "Asia/Dubai"
    And the fake CMDB holds the seeded estate "fixtures/cmdb/estate-d-minus-1.json" for business date D-1

  Scenario: AGAP-J13-S1 Daily snapshot lands, passes quality checks and produces a drift report on time
    When the daily snapshot job for D-1 runs at 02:00
    Then the snapshot for D-1 is marked current before 06:00
    And the data quality report shows 0 failed critical checks
    And the drift report lists "running but not in CMDB" for "fraud-scoring"
    And the drift report lists "retired in EA but running" for "legacy-statements"
    And the drift report lists "version mismatch" for "transfers-service"
    And every reported value shows its lineage back to the source system

  Scenario: AGAP-J13-S2 Intraday CDC delta updates the estate provisionally
    Given the snapshot for D-1 is current
    When the CMDB emits a change event that sets "fraud-scoring" to "operational"
    Then within 15 minutes the estate view shows "fraud-scoring" as registered marked "provisional"

  Scenario: AGAP-J13-S3 A failed critical quality check quarantines the batch and alerts
    Given the snapshot for D-1 contains 2 CIs with the same identity
    When the daily snapshot job for D-1 runs at 02:00
    Then the batch is quarantined and the snapshot for D-2 stays current
    And a staleness alert is raised when no snapshot newer than 26 hours exists at 06:30
