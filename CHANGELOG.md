# Changelog

All notable changes to this project are documented here. The format loosely
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project
uses [Semantic Versioning](https://semver.org/).

## [2.2.0] - 2026-12-09

### Added

- `pyproject.toml` (PEP 621) replaces `setup.py`, so the package builds a wheel
  and an sdist with `python -m build`.
- A release workflow that builds both artifacts on every `v*` tag, verifies the
  wheel in a clean virtualenv, and attaches them to the GitHub release.
- A `Dockerfile`, so the linter runs wherever there is a container runtime and
  no Python.
- `container-lint --version`.
- CI now tests Python 3.10 through 3.13, builds the distribution, and lints the
  project's own `Dockerfile`.

### Changed

- Minimum supported Python is 3.10. Python 3.9 reached end of life in October
  2025 and is no longer available on GitHub's Ubuntu runners, so the previous
  `>=3.9` claim could not be tested.

### Fixed

- Tests read the package version instead of hard-coding `2.1.0`, so a version
  bump no longer breaks the suite.

## [2.1.0]

- Compose file checks, SARIF output, pre-commit hook, composite GitHub Action.

## [2.0.0]

- Rule ids aligned with hadolint's `DL30xx` naming.

## [1.0.0]

- First release: Dockerfile linting without a Docker daemon.
