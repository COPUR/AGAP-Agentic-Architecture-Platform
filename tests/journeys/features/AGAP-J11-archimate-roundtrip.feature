@mvp2 @AGAP-J11
Feature: AGAP-J11 ArchiMate 3.2 Open Exchange import and export round-trip
  As an enterprise architect
  I want to import an ArchiMate model from our EA tool, enrich it with delivery facts and export it back
  So that the EA repository and AGAP stay in sync without losing content

  Background:
    Given the AGAP stack is running with the Keycloak realm "agap"
    And I sign in to the AGAP console through Keycloak as "arch.user" with role "architect"

  Scenario: AGAP-J11-S1 Lossless round-trip of a model exported from an EA tool
    When I import the ArchiMate exchange file "fixtures/ea/bank-baseline.oef.xml"
    And I export the same model without changes to "out/bank-baseline.roundtrip.xml"
    Then the exported file validates against the ArchiMate 3.2 exchange schema
    And the exported model has the same elements, relationships, properties and views as the imported one

  Scenario: AGAP-J11-S2 Delivery facts are exported as properties after a promotion
    Given the imported model contains the application component "Transfers Service"
    And checkpoint "C1" of product "payments-demo" was promoted to "integration"
    When I export the model to "out/bank-after-c1.xml"
    Then the element "Transfers Service" carries the property "agap:deployedCheckpoint" with value "C1" for "integration"
    And the file still validates against the ArchiMate 3.2 exchange schema

  Scenario: AGAP-J11-S3 Conflicting edits are sent to human review, not overwritten
    Given the EA tool changed the owner of "Transfers Service" to "team-a" since the last sync
    And AGAP changed the owner of "Transfers Service" to "team-b" since the last sync
    And the owner attribute has no configured master
    When the bidirectional sync runs
    Then an "ea-conflict" review for "Transfers Service" owner appears in the approval queue
    And neither value is written to the EA tool until the review is decided
