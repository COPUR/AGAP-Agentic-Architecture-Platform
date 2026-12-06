@AGAP-J23
Feature: AGAP-J23 Formal CMMI Level 4 appraisal readiness
  As a process owner
  I want objective evidence collected early and a readiness pack for a formal external appraisal
  So that an authorized appraiser can assess us at CMMI Level 4 without a last-minute scramble

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has been delivering increments with approvals, promotions and git history

  @mvp2
  Scenario: AGAP-J23-S1 Evidence is captured and mapped to practice areas
    Given I sign in to the AGAP console through Keycloak as "head.delivery" with role "auditor"
    When I open the evidence repository of "payments-demo"
    Then I see evidence items collected from telemetry, the product backlog and git
    And every item is mapped to a practice area of the current CMMI model
    And no item was created only by a language model
    And a gap summary lists practice areas that still have too few items

  @mvp4
  Scenario: AGAP-J23-S2 A gap analysis opens corrective actions
    Given I sign in to the AGAP console through Keycloak as "head.delivery" with role "auditor"
    When I run a CMMI Level 4 gap analysis for "payments-demo"
    Then the report shows coverage for each in-scope practice area
    And every practice area below the coverage threshold has a corrective action card
    And the control limits on the DORA metrics are not changed by running the analysis

  @mvp5
  Scenario: AGAP-J23-S3 A mock appraisal gives an appraiser access only to the evidence pack
    Given a CMMI evidence pack for "payments-demo" has been snapshotted
    And I sign in through Keycloak as "atl.appraiser" with role "appraiser" for 7 days
    When I open the appraisal workspace
    Then I can view and export only the evidence pack and process metrics
    And I cannot view secrets, source code or personal data
    And every access is written to the audit log
    When the mock appraisal records a finding against a practice area
    Then a corrective action card is opened and the readiness dashboard shows the finding
