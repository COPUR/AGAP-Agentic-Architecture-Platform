@mvp0 @AGAP-J2
Feature: AGAP-J2 AGAP designs and scaffolds a feature increment in the sandbox
  As a business analyst
  I want AGAP to propose a grounded design and a scaffold for my feature
  So that I get a running sandbox increment without writing the boilerplate

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And the model provider mode is "scripted"
    And the exception handling level for domain "payments" is 3

  Scenario: AGAP-J2-S1 Design is produced as validated JSON and grounded in the glossary
    Given feature "AGAP-F-1" is "PROPOSED" in product "payments-demo"
    When the feature increment workflow for "AGAP-F-1" runs its design step
    Then the design is stored as JSON that validates against the "ServiceDesign" schema
    And every identifier in the design is a glossary term or comes from the feature
    And the cost ledger records the model calls of the design step

  Scenario: AGAP-J2-S2 An unknown term suspends the workflow for a human at level 3
    Given feature "AGAP-F-2" uses the term "cardPossessor" that is not in the glossary
    When the feature increment workflow for "AGAP-F-2" runs its design step
    Then the workflow status is "SUSPENDED" waiting for "glossary-review"
    And the approval queue shows the suggestion "Cardholder" for "cardPossessor"
