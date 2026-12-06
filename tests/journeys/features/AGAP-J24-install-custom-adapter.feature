@mvp2 @AGAP-J24
Feature: AGAP-J24 A custom adapter is installed and can be enabled only after conformance passes
  As a platform operator
  I want to install a vendor or in-house adapter without changing the core
  So that we can connect any brand or a custom component safely

  Background:
    Given the AGAP sandbox is running with the Keycloak realm "agap"
    And I sign in to the AGAP console through Keycloak as "operator.user" with role "platform-operator"
    And a signed custom adapter package "inhouse-code-host-1.0.0" is available, implementing the "code-host" port at SPI version "1.x"

  Scenario: AGAP-J24-S1 Conformance must pass before the adapter can be enabled
    When I install the package "inhouse-code-host-1.0.0" into the adapter registry
    Then the registry shows it as installed, version "1.0.0", status "disabled"
    And the core services did not restart
    When I try to enable "inhouse-code-host-1.0.0" before conformance tests have run
    Then enabling is refused with the reason "conformance tests have not passed"
    When the conformance tests for every capability in its manifest pass
    And I enable "inhouse-code-host-1.0.0" with a read-only vault credential
    Then the adapter is enabled and discovery can use it as a code host
    And the core still depends only on the canonical "code-host" port

  Scenario: AGAP-J24-S2 A failing conformance suite leaves the adapter disabled
    Given I have installed package "inhouse-code-host-1.0.1" whose manifest declares incremental sync
    When the conformance tests fail on the incremental-sync case
    Then the adapter stays disabled
    And the last good enabled version, if any, keeps serving discovery
