# Run container-lint without installing Python on the host or in CI.
#
#   docker build -t container-lint .
#   docker run --rm -v "$PWD:/work" container-lint .
#   docker run --rm -v "$PWD:/work" container-lint . --format sarif
#
# The image is deliberately small: the linter is pure Python and only needs
# PyYAML, so there is no Docker CLI, no daemon socket and no network access.
FROM python:3.12-slim AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /opt/container-lint

COPY pyproject.toml README.md LICENSE ./
COPY container_lint ./container_lint

RUN pip install --no-cache-dir . \
    && useradd --create-home --uid 10001 linter \
    && rm -rf /opt/container-lint

USER linter
WORKDIR /work

ENTRYPOINT ["container-lint"]
CMD ["."]
