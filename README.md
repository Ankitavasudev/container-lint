# container-lint

[![Live demo](https://img.shields.io/badge/%E2%96%B6%20LIVE%20DEMO-container--lint-f0a020?style=for-the-badge&logo=googlechrome&logoColor=white)](https://ankitavasudev.github.io/container-lint/)

[![CI](https://github.com/Ankitavasudev/container-lint/actions/workflows/ci.yml/badge.svg)](https://github.com/Ankitavasudev/container-lint/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/Ankitavasudev/container-lint?logo=github)](https://github.com/Ankitavasudev/container-lint/releases)
[![Python](https://img.shields.io/badge/python-3.10%20%7C%203.11%20%7C%203.12%20%7C%203.13-blue?logo=python&logoColor=white)](https://github.com/Ankitavasudev/container-lint/blob/main/pyproject.toml)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Lint Dockerfiles and `docker-compose.yml` files **without a Docker daemon**.
Pure Python, one dependency (`pyyaml`), usable as a library or a CLI.

![container-lint demo](docs/demo.png)

```bash
pip install git+https://github.com/Ankitavasudev/container-lint@v2.2.0
container-lint path/to/Dockerfile
container-lint .                    # walk the tree for Dockerfiles + compose files
container-lint Dockerfile --format json --fail-on error
container-lint . --format sarif     # GitHub code scanning
```

Exit codes: `0` clean, `1` findings at or above `--fail-on` (default `warning`),
`2` nothing to lint. That makes it drop-in for CI.

## Install

```bash
pip install container-lint
```

That is the whole install: one pure-Python dependency (`pyyaml`), no Docker
daemon, no network, Python 3.10+.

Prefer a pinned artifact or no Python at all?

```bash
# the wheel attached to each release, for CI that pins exact artifacts
pip install https://github.com/Ankitavasudev/container-lint/releases/download/v2.2.0/container_lint-2.2.0-py3-none-any.whl

# or straight from the repository
pip install git+https://github.com/Ankitavasudev/container-lint@v2.2.0

# or the published image (linux/amd64, linux/arm64)
docker run --rm -v "$PWD:/work" ghcr.io/ankitavasudev/container-lint:latest .
```

`container-lint --version` prints the version that is actually installed.
Releases are published to PyPI and GHCR by
[`.github/workflows/publish.yml`](.github/workflows/publish.yml); the one-time
setup is in [docs/PUBLISHING.md](docs/PUBLISHING.md).

Python 3.10+ and `pyyaml` are the only requirements — no Docker daemon, no network.
From a clone, `pip install .` does the same thing and keeps `examples/` around.

### Docker

If the runner has a container runtime but no Python, use the image:

```bash
docker build -t container-lint .
docker run --rm -v "$PWD:/work" container-lint . --format sarif
```

The image ships no Docker CLI and mounts no daemon socket, because the linter
never needs either.

## Rules

Rule ids follow [hadolint](https://github.com/hadolint/hadolint)'s `DL30xx`
naming so existing ignore-lists keep working.

| Rule | Severity | Check |
|---|---|---|
| `DL3007` | warning | base image has no tag or digest, or uses `:latest` |
| `DL3022` | info | multi-stage build where no stage is named with `AS` |
| `DL3008` | warning | `apt-get install` without `-y` (build would hang) |
| `DL3009` | info | `/var/lib/apt/lists` not removed after installing |
| `DL3015` | warning | `apt-get upgrade` inside the image |
| `DL4006` | warning | download piped straight into a shell interpreter |
| `DL3045` | warning | `COPY . .` pulls in the whole build context |
| `DL3020` | info | `ADD` from a URL — `COPY` is enough |
| `DL3002` | warning | no `USER`, or `USER root` |
| `DL3025` | info | shell-form `CMD`, which breaks signal handling |
| `DL3013` | info | `EXPOSE` on a privileged port (<1024, excluding 80/443) |

Compose files get their own checks:

| Rule | Severity | Check |
|---|---|---|
| `DC001` / `DC002` / `DC003` | error | file shape is not a `services` mapping |
| `DC100` | warning | service image is unpinned |
| `DC200` | error | `privileged: true` |
| `DC201` | warning | `network_mode: host` |
| `DC300` | info | port published on every interface |
| `DC400` | warning | hardcoded secret in `environment` |

Secrets that come from `${VAR}` are not flagged, and neither are obvious
placeholders (`changeme`, `xxx`, …).

Two findings sit outside the tables: `FILE_READ` when a path cannot be opened
and `FILE_ENCODING` when a file is not valid UTF-8. Both are `error` level,
because silently skipping a file is worse than failing on it.

## Try it

`examples/` contains a deliberately broken Dockerfile and compose file:

```bash
container-lint examples
# 14 issue(s): 1 error, 8 warning, 5 info
```

## Library use

```python
from container_lint import DockerfileLinter, DockerComposeLinter

for issue in DockerfileLinter().lint("Dockerfile"):
    print(issue.severity, issue.rule, issue.message)

DockerComposeLinter().lint("docker-compose.yml")
```

Both linters also expose `lint_lines(lines, filename)` / `lint_data(dict, filename)`
so you can lint strings from a test or an HTTP request without touching disk.
`LintIssue.as_dict()` returns the JSON shape used by `--format json`.

## CI

```yaml
- uses: actions/checkout@v4
- uses: actions/setup-python@v5
  with:
    python-version: "3.11"
- run: pip install .
- run: container-lint . --fail-on error
```

See [docs/cicd-integration.md](docs/cicd-integration.md) for GitLab and
pre-commit variants.

## GitHub Action

The repo is a composite action, so there is nothing to install:

```yaml
- uses: actions/checkout@v4
- uses: Ankitavasudev/container-lint@v2
  with:
    paths: .
    fail-on: warning      # error | warning | info | never
    format: text          # text | json | sarif
```

## SARIF and code scanning

`--format sarif` emits a SARIF 2.1.0 log, so findings land in the repository's
Security tab beside CodeQL:

```yaml
- run: pip install git+https://github.com/Ankitavasudev/container-lint@v2.2.0
- run: container-lint . --format sarif > container-lint.sarif
- uses: github/codeql-action/upload-sarif@v3
  with:
    sarif_file: container-lint.sarif
```

## pre-commit

```yaml
repos:
  - repo: https://github.com/Ankitavasudev/container-lint
    rev: v2.2.0
    hooks:
      - id: container-lint
```

The hook only runs on `Dockerfile*`, `*.dockerfile`, `docker-compose*.yml` and
`compose.yml`, so it stays out of the way elsewhere.

## Development

```bash
pip install -e ".[dev]"
python -m pytest -q
```

58 tests, no network, no Docker.

## License

MIT — see [LICENSE](LICENSE).

