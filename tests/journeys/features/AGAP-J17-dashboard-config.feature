@AGAP-J17
Feature: AGAP-J17 The dashboard takes inputs, shows the AI-driven SDLC and configures delivery
  As a product owner
  I want one dashboard for inputs, progress and delivery settings
  So that I can steer the product without reading logs

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has an approved Product Charter
    And I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"

  @mvp1
  Scenario: AGAP-J17-S1 Input sets 1 to 4 are uploaded and validated from the dashboard
    When I upload a Gherkin feature file to input set 1, an OpenAPI file to input set 2, an SLO file to input set 3 and select the skill pack "EU DORA" for input set 4
    Then each input set shows a status of "valid" or a list of problems in plain language
    And the invalid OpenAPI file, if any, names the line and rule that failed

  @mvp1
  Scenario: AGAP-J17-S2 The AI-SDLC monitor shows live progress
    Given an increment of "payments-demo" is being built
    When I open the SDLC monitor
    Then I see the current lifecycle step, the active orchestrator and agents, the increment, the journeys green and red, the checkpoint timeline, approvals waiting and the model cost so far
    And the view updates without a page reload when the increment reaches its checkpoint

  @mvp3
  Scenario: AGAP-J17-S3 Destinations, rollout, DORA targets, phase events, feature sets, release dates and costs are configured
    When I set the destination of "staging" to the GitOps target "staging-cluster/payments"
    And I set the rollout strategy of "pilot-prod" to "canary 5/25/50/100 with auto-abort"
    And I set the DORA target "change failure rate" to "below 10%"
    And I subscribe to the phase event "gate waiting" by email
    And I remove the expected feature set "statements export"
    And I plan release "R1" for "2027-02-15" with a budget of "12000 EUR"
    Then the destination dry-run for "staging" succeeds
    And removing "statements export" creates a removal increment waiting for approval
    And release "R1" shows its forecast cost against the budget
    When the forecast cost of release "R1" exceeds its budget
    Then the release asks for approval before more work is scheduled
