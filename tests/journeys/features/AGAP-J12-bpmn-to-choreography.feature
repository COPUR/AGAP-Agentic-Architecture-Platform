@mvp2 @AGAP-J12
Feature: AGAP-J12 BPM process import becomes a choreography proposal
  As a business architect
  I want a BPMN 2.0 process from our BPM repository turned into events, agent tasks and a workflow skeleton
  So that the process is implemented as governed choreography after human review

  Background:
    Given the AGAP stack is running with the Keycloak realm "agap"
    And I sign in to the AGAP console through Keycloak as "arch.user" with role "architect"

  Scenario: AGAP-J12-S1 BPMN import produces AsyncAPI events, a Temporal skeleton and Gherkin paths
    When I import the BPMN 2.0 file "fixtures/bpm/loan-origination.bpmn" exported from the BPM repository
    Then the choreography proposal lists 3 bounded contexts from the 3 pools
    And each of the 5 message flows becomes an event type in the generated AsyncAPI 3.0 document
    And the exclusive gateway "credit decision" becomes a decision step in the workflow skeleton
    And one Gherkin scenario is generated for each of the 4 end-to-end paths
    And the proposal is waiting for "choreography-review"

  Scenario: AGAP-J12-S2 Nothing is generated before the proposal is approved
    Given the choreography proposal for "loan-origination" is waiting for review
    When I sign in as "approver.user" with role "approver" and approve it
    Then a feature increment is started for each generated feature
    And the traceability view links each increment to the BPMN process "loan-origination"
