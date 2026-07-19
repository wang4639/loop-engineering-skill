# Changelog

All notable changes to this project are documented here.

## [1.0.2] - 2026-07-20

### Changed

- Added one-line quick-install commands above the existing reliable install-or-update scripts for Codex, Claude Code, and other Agent Skills clients.
- Kept the checked, repeatable installation flows as the fallback for failed installs, existing target directories, and updates.

## [1.0.1] - 2026-07-20

### Fixed

- Updated Codex installation paths to the current official `.agents/skills` locations.
- Replaced fragile one-line clone examples with repeatable install-or-update commands for PowerShell and Bash.
- Added post-install `SKILL.md` checks, shell guidance, and troubleshooting for existing directories and network failures.
- Clarified that the Agent Skills specification defines the package format, while each client defines its own discovery path.

## [1.0.0] - 2026-07-16

### Added

- Initial public release candidate of the Loop Engineering skill.
- Bundled Loop template package version 1.1.0.
- Project contract, evidence matrix, budget circuit breakers and resumable state workflow.
- Independent delivery-package builder and validation scripts.
- Cold-start completed example and representative skill eval prompts.
- Repository-level authorship, citation, security and contribution documentation.
