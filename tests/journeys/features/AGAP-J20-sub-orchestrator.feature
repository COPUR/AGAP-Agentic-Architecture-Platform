@mvp2 @AGAP-J20
Feature: AGAP-J20 A sub-orchestrator is added for a subproduct and shares the chief's memory safely
  As a product owner
  I want to add an orchestrator for a subproduct
  So that work scales out while knowledge stays consistent

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has a chief orchestrator with product memory containing the glossary term "beneficiary"

  Scenario: AGAP-J20-S1 Spawned sub-orchestrator reads product memory and uses the allowed model
    Given I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"
    When I add a sub-orchestrator for subproduct "payments-notifications" with model provider "local" and exception level 3
    Then the sub-orchestrator "payments-notifications" is running under the chief of "payments-demo"
    And it can read the glossary term "beneficiary" from product memory
    And its exception level cannot be set higher than the chief's

  Scenario: AGAP-J20-S2 Writes to product memory need promotion and restricted data never goes to cloud
    Given the sub-orchestrator "payments-notifications" is running
    When it adds the pattern "notification retry policy" to product memory
    Then the pattern is pending promotion and not visible to other orchestrators
    When the chief approves the promotion
    Then the pattern is visible in product memory with its origin "payments-notifications"
    When I change the model provider of "payments-notifications" to "cloud" for data class "restricted"
    Then the change is refused by policy with the reason "restricted data stays on local models"
