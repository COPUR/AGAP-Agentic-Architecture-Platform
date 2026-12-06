@mvp2 @AGAP-J16
Feature: AGAP-J16 Discovery finds existing assets and AGAP recommends reuse before build
  As a product owner
  I want AGAP to find what my organisation already has
  So that we do not pay to build it twice

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And a seeded estate with git repositories, an API registry, a CMDB and a BPM repository
    And the estate contains a healthy service "customer-profile" exposing "GET /customers/{id}"
    And product "loans-modern" needs the capability "look up a customer by id"

  Scenario: AGAP-J16-S1 Reuse is recommended with the cost avoided
    Given I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"
    When I connect the estate sources in read-only mode and run discovery for "loans-modern"
    Then the reuse report recommends "customer-profile" for "look up a customer by id"
    And the recommendation shows its fit score, owner and the estimated cost avoided
    And no source system received a write request
    When I accept the recommendation
    Then the design of "loans-modern" consumes "GET /customers/{id}" instead of building it

  Scenario: AGAP-J16-S2 Building anyway needs a recorded reason
    Given the reuse report recommends "customer-profile" for "look up a customer by id"
    And I sign in to the AGAP console through Keycloak as "po.user" with role "product-owner"
    When I choose "build anyway" without a reason
    Then I am asked for a reason before I can continue
    When I give the reason "needs a different data residency"
    Then the decision and reason appear in the product decision log
