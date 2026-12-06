@mvp3 @AGAP-J22
Feature: AGAP-J22 DORA metrics are managed quantitatively with control limits (CMMI Level 4)
  As a head of delivery
  I want process baselines and control limits on our DORA metrics
  So that we act on real process changes and can show EU DORA maturity with evidence

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has 24 recorded releases with lead times
    And I sign in to the AGAP console through Keycloak as "head.delivery" with role "auditor"

  Scenario: AGAP-J22-S1 A process performance baseline and control limits are shown
    When I open the quantitative management view of "payments-demo"
    Then the lead-time chart shows a centre line and upper and lower control limits computed from the 24 releases
    And each EU DORA obligation area shows its measure, objective and status

  Scenario: AGAP-J22-S2 A point outside the control limits opens a corrective action
    When release 25 of "payments-demo" has a lead time above the upper control limit
    Then a special-cause signal is raised for "lead time"
    And a corrective action card is opened and linked to release 25
    And the control limits are not recomputed until a process change is recorded
