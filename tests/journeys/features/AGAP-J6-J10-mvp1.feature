@mvp1
Feature: AGAP MVP-1 Governed Integration journeys (AGAP-J6..J10)
  As platform users
  We want estate insight, quality targets, governed promotion to Integration, Slack approvals and portal registration
  So that sandbox increments become governed Integration releases

  Background:
    Given the AGAP stack is running with the Keycloak realm "agap"
    And product "payments-demo" has checkpoint "C1" verified in "sandbox"

  @AGAP-J6
  Scenario: AGAP-J6-S1 Architect ingests estate insight from an API repo, a database and an IaC plan
    Given I sign in to the AGAP console through Keycloak as "arch.user" with role "architect"
    When I register the API repository "fixtures/estate/api-repo", the database connection "ESTATE_DB_URL" with a read-only role and the plan file "fixtures/estate/plan.json"
    Then the estate view shows 4 APIs, 12 tables and 9 IaC resources
    And the estate view flags 1 API without an owner
    And no secret value from the plan file is stored

  @AGAP-J7
  Scenario: AGAP-J7-S1 SLOs and DORA targets are imported and shown against the baseline
    Given I sign in to the AGAP console through Keycloak as "arch.user" with role "architect"
    When I import the OpenSLO file "fixtures/quality/payments.slo.yaml" and the DORA target sheet "fixtures/quality/dora-targets.yaml"
    Then the quality view shows the SLO "transfer-availability" with target "99.9%"
    And the DORA view shows lead time, deployment frequency, change failure rate and recovery time for "payments-demo"

  @AGAP-J8
  Scenario: AGAP-J8-S1 Promotion to Integration is blocked by the policy gate when coverage is too low
    Given checkpoint "C1" has coverage 80%
    When I sign in as "ba.user" with role "ba" and request promotion of "C1" to "integration"
    Then the promotion status is "BLOCKED" with the reason "coverage below 85%"
    And no approval request is created

  @AGAP-J8
  Scenario: AGAP-J8-S2 Promotion to Integration passes the gate and waits for one approval
    Given checkpoint "C1" has coverage 91% and a green journey report
    When I sign in as "ba.user" with role "ba" and request promotion of "C1" to "integration"
    And I sign in as "approver.user" with role "approver" and approve the promotion
    Then within 10 minutes "integration" runs checkpoint "C1"
    And the event "agap.release.promoted" is published for "C1" in "integration"

  @AGAP-J9
  Scenario: AGAP-J9-S1 A signed Slack approval is accepted and an unsigned one is refused
    Given a promotion of "C1" to "integration" is waiting for approval
    When the Slack interactive callback for "approver.user" arrives with a valid signature
    Then the promotion approval is recorded with evidence type "slack-signature" and verified "true"
    But a second callback with an invalid signature is answered with status 401 and changes nothing

  @AGAP-J10
  Scenario: AGAP-J10-S1 Promoted components appear in the developer portal with owner and API docs
    Given checkpoint "C1" runs in "integration"
    When I sign in to the developer portal through Keycloak as "dev.user" with role "developer"
    Then the catalog shows the component "payments-demo-transfers" owned by "team-payments"
    And the component links its OpenAPI definition, its SLO "transfer-availability" and checkpoint "C1"
