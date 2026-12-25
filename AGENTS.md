# AGENTS.md

Guidance for AI coding agents working in this repository.

## Overview

Monorepo of Docker images published to Docker Hub as `petercb/<name>`. Each top-level directory is an independent image with its own `Dockerfile`, `entrypoint.sh`, `container-structure-test.yaml` and `README.md`:

- `minecraft-java/` — PaperMC server on `eclipse-temurin:26-jre` (ports 25565, 25575)
- `velocity-proxy/` — Velocity proxy on `eclipse-temurin:26-jre` (port 25577)
- `minecraft-bedrock/` — Bedrock Dedicated Server on Chainguard `wolfi-base`, amd64 only. Multi-stage (`build` → `runtime`); configured via env vars mapped to `server.properties` by `set-property` using `property-definitions.json`. Also has `manifests/` (kustomize for Kubernetes) and `build-env.sh` (forces `linux/amd64`, sourced by `local-build-test.sh`).

## Commands

- Build and test one image locally: `./local-build-test.sh minecraft-java` (omit the arg to do all). Requires Docker and `container-structure-test`.
- Lint (pre-commit: hadolint, yamllint, shellcheck, whitespace fixes, CircleCI config validate): `pre-commit run --all-files`

## Versioning and release conventions

- The version lives in `ARG`s at the top of each Dockerfile (`VERSION`, or `*_VERSION` + `BUILD_ID`, plus `UUID` — the PaperMC `fill-data.papermc.io` object hash for the jar). Updating a Java/Velocity release means changing all of these together (see git history, e.g. "update to 26.3-278").
- CI extracts the version with `grep '^ARG ' Dockerfile | cut -d' ' -f2` and `eval`s it, then expects a `VERSION` variable. Keep `ARG VERSION=...` defined as simple `NAME=value` lines (dependent ARGs like `VERSION="${A}-${B}"` must come after their inputs).
- The image JRE major version is asserted in `container-structure-test.yaml` (e.g. `Temurin-26\.`); bump both together when changing the base image.

## CI (CircleCI)

- `.circleci/config.yml` is a dynamic-config setup workflow: `path-filtering` maps changed directories to pipeline parameters (`build-mj`, `build-mb`, `build-velocity`) so only touched images build.
- `.circleci/continue_config.yml` has the shared `buildx` command: multi-arch build (`linux/arm64/v8,linux/amd64`, bedrock is amd64 only) pushing `:$VERSION-<pipeline#>`, runs container-structure-test against it, then pushes `:$VERSION` and `:latest`.
- Adding a new image requires a path-filter mapping in `config.yml` and a parameter plus `when` block in `continue_config.yml`.
- Dockerfiles use `# hadolint ignore=` comments where lint rules are intentionally skipped; follow that pattern rather than disabling hadolint.
