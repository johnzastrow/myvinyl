# myvinyl container image: small, non-root, read-only friendly. Data lives in /data.
# Images are pinned by digest so builds are repeatable; Dependabot proposes new digests weekly.

# --- Build: install locked dependencies and the app into a virtualenv ----------------------
FROM python:3.13-slim@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS build
COPY --from=ghcr.io/astral-sh/uv:0.11.20@sha256:eaa5f1a3305307aaf9e67fe2bbba1d85ebbb2d8a63bce23af21797bfafbe0f8b /uv /usr/local/bin/uv
WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/app/.venv
# Dependencies first so they cache between code changes.
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --locked --no-dev --no-install-project
# The package metadata names the license files, so the build needs them too.
COPY LICENSE NOTICE.md ./
COPY src ./src
RUN uv sync --locked --no-dev --no-editable

# --- Runtime -------------------------------------------------------------------------------
FROM python:3.13-slim@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7
RUN groupadd --system --gid 10001 myvinyl \
 && useradd --system --uid 10001 --gid myvinyl --home-dir /data --shell /usr/sbin/nologin myvinyl \
 && mkdir -p /data \
 && chown myvinyl:myvinyl /data
COPY --from=build /app/.venv /app/.venv
ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    MYVINYL_DB=/data/myvinyl.db
USER myvinyl
WORKDIR /data
VOLUME ["/data"]
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=3)"]
CMD ["myvinyl", "--host", "0.0.0.0", "--port", "8000"]
