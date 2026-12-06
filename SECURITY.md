# Security policy

## Reporting a vulnerability

Please report suspected vulnerabilities privately through GitHub's **"Report a vulnerability"** button (Security → Advisories) on this repository. Do not open a public issue or pull request for a security problem.
We aim to acknowledge reports within 3 working days and to agree a fix and disclosure timeline with you.

## Supported versions

The project is pre-release (Draft MVP). Only the `main` branch is supported.

## Secrets

This repository must never contain credentials, tokens, private hostnames or personal data. Pushes are scanned by gitleaks in CI and by GitHub secret scanning with push protection.
