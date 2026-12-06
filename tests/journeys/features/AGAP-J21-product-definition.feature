@mvp1 @AGAP-J21
Feature: AGAP-J21 The product owner defines vision, customers, endpoints, API keys and third parties
  As a product owner
  I want to describe my product once and get sensible endpoint suggestions
  So that design and compliance records start correct

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And product "payments-demo" has an approved Product Charter
    And I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"

  Scenario: AGAP-J21-S1 Endpoints are recommended from use cases and third parties are registered
    When I enter the vision "instant transfers between own accounts"
    And I add the use case "transfer money between my accounts" for the in-house customer "retail mobile app"
    Then AGAP recommends the provided endpoint "POST /transfers" with an idempotency key
    When I accept the recommendation and add the consumed endpoint "GET /accounts/{id}" from the registry
    And I add the third-party integration "SMS provider" with criticality "important"
    Then an OpenAPI draft for "payments-demo" lints without errors
    And the third-party register lists "SMS provider" with its criticality and a missing exit plan warning

  Scenario: AGAP-J21-S2 The API key strategy is enforced by policy
    When I choose the API key strategy "OAuth 2.1 client credentials, rotate every 90 days, vault-stored"
    Then the strategy is saved for every environment of "payments-demo"
    When an increment adds a plaintext API key to its configuration
    Then the policy gate blocks the increment with the reason "keys must come from the vault"
