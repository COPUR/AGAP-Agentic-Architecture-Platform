@mvp2 @AGAP-J25
Feature: AGAP-J25 A faulty adapter is isolated and the platform stays healthy
  As a platform operator
  I want a failing adapter to be contained
  So that the rest of AGAP keeps working

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And the custom adapter "inhouse-code-host" is enabled for product "payments-demo"
    And the last good discovery snapshot for "payments-demo" is less than 26 hours old

  Scenario: AGAP-J25-S1 A hanging adapter times out, the breaker opens, and the core stays up
    Given I sign in to the AGAP console through Keycloak as "operator.user" with role "platform-operator"
    When "inhouse-code-host" stops responding to port calls
    Then each in-flight call fails within the configured timeout
    And the circuit breaker of "inhouse-code-host" opens
    And the adapter is marked unhealthy
    And the AGAP control-plane health probe stays green
    And other enabled adapters keep serving their ports

  Scenario: AGAP-J25-S2 Degraded mode serves the last good snapshot
    Given the circuit breaker of "inhouse-code-host" is open
    When I open the reuse report of "payments-demo"
    Then I see the last good discovery snapshot with a staleness warning
    And a write that needs "inhouse-code-host" is refused with a clear error
    And I can still open the dashboard, the Product Charter and the approval queue
    When I disable "inhouse-code-host"
    Then the platform remains healthy and the adapter can be uninstalled
