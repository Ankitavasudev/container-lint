# Publishing container-lint

Two channels go live from the same release: **PyPI** (Trusted Publishing, no
token) and **GHCR** (the workflow's `GITHUB_TOKEN`). Both are already wired in
`.github/workflows/publish.yml`; only the one-time PyPI setup needs a human.

## 1. PyPI Trusted Publisher (one time, ~2 minutes)

1. Sign in to <https://pypi.org> and create the project `container-lint`
   (or add a *pending publisher* before the first upload).
2. Go to **Your projects → container-lint → Publishing** and add a
   **GitHub** trusted publisher with:
   - Owner: `Ankitavasudev`
   - Repository: `container-lint`
   - Workflow: `publish.yml`
   - Environment: `pypi`
3. In the GitHub repo, create an environment named `pypi`
   (Settings → Environments → New environment). No secrets are needed.

## 2. Publish a release

```bash
git tag v2.3.0 && git push origin v2.3.0     # release workflow attaches artifacts
gh release create v2.3.0 --generate-notes
```

Publishing the release triggers `Publish`, which uploads the sdist and wheel to
PyPI and pushes `ghcr.io/ankitavasudev/container-lint:2.3.0` (plus `2.3`,
`latest`) for `linux/amd64` and `linux/arm64`.

To backfill the current version without a new tag:

```bash
gh workflow run publish.yml --ref v2.2.0
```

## 3. GitHub Marketplace (one click)

The action metadata already lives in `action.yml`. To list it:

1. Draft a release that contains `action.yml` (the workflow above does).
2. On the *Edit release* page tick **Publish this Action to the GitHub
   Marketplace**, pick a category (e.g. *Code quality*), agree to the terms.

After that anyone can write:

```yaml
- uses: Ankitavasudev/container-lint@v2
```

## 4. Verify

```bash
pip install container-lint && container-lint --version
docker run --rm -v "$PWD:/work" ghcr.io/ankitavasudev/container-lint:latest .
```
