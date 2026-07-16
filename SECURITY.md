# Security Policy

## Supported versions

Security fixes are applied to the latest release of Loop Engineering.

## Reporting a vulnerability

Please do not disclose exploitable vulnerabilities in a public issue. Use GitHub's private vulnerability reporting for the canonical repository:

<https://github.com/wang4639/loop-engineering-skill/security/advisories/new>

Include the affected version, reproduction steps, impact and any suggested mitigation. Do not include real API keys, tokens, cookies, private data or production credentials.

## Security boundary

The bundled template performs local filesystem operations through PowerShell. It does not require an API key, call an external model provider or publish data by itself. Projects created from the template may add external integrations; those projects are responsible for their own credential handling and authorization boundaries.
