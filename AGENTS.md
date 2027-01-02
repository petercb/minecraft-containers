# AGENTS.md

Guidance for AI coding agents working in this repository.

## Overview

Monorepo of Docker images published to Docker Hub as `petercb/<name>`. Each top-level directory is an independent image with its own `Dockerfile`, `entrypoint.sh`, `container-structure-test.yaml` and `README.md`:

- `minecraft-java/` — PaperMC server on `eclipse-temurin:25-jre` (ports 25565, 25575)
- `velocity-proxy/` — Velocity proxy on `eclipse-temurin:25-jre` (port 25577)
- `minecraft-bedrock/` — Bedrock Dedicated Server on Chainguard `wolfi-base`, amd64 only. Multi-stage (`build` → `runtime`); configured via env vars mapped to `server.properties` by `set-property` using `property-definitions.json`. Also has `manifests/` (kustomize for Kubernetes) and `build-env.sh` (forces `linux/amd64`, sourced by `local-build-test.sh`).

## Commands

- Build and test one image locally: `./local-build-test.sh minecraft-java` (omit the arg to do all). Requires Docker and `container-structure-test`.
- Lint (pre-commit: hadolint, yamllint, shellcheck, whitespace fixes, CircleCI config validate): `pre-commit run --all-files`

## Versioning and release conventions

- The version lives in a single `ARG VERSION=...` in each Dockerfile, and [Renovate](renovate.json) keeps it current:
  - Paper and Velocity use `<version>-<build>` (e.g. `26.3-278`). The Dockerfile's `fetch` stage splits it, looks the build up on the PaperMC Fill API, downloads the jar and verifies its SHA-256, so there is no hash to maintain by hand. Renovate reads only `STABLE`-channel builds (`?channel=STABLE`, which only the per-version builds endpoint supports) from the `registryUrls` listed per project in `renovate.json`'s `packageRules`, so add a new Minecraft/Velocity version there when one appears (custom datasource `papermc`).
  - Bedrock uses the plain Bedrock version (e.g. `1.26.71.1`), taken from the stable Linux link on the minecraft.net download API (custom datasource `bedrock-server`).
  - To bump manually, change only `ARG VERSION`.
- The default `JAVA_OPTS` is not an `ENV`: the `fetch` stage writes PaperMC's recommended flags (from the Fill version endpoint) to `/java-opts.txt`, falling back to a `default_opts` string in the Dockerfile when the API lists none, plus `-XX:MaxRAMPercentage` (and `InitialRAMPercentage` for Paper) so the heap follows the container memory limit, and `entrypoint.sh` uses it unless `JAVA_OPTS` is set. `JAVA_OPTS_APPEND` is added after it, so extra flags can be set without replacing the defaults.
- CI extracts the version with `grep '^ARG ' Dockerfile | cut -d' ' -f2` and `eval`s it, then expects a `VERSION` variable. Keep `ARG VERSION=...` defined as simple `NAME=value` lines, and don't add valueless `ARG VERSION` redeclarations in other stages (`eval` would try to run them as a command). Pass values between stages through files instead (see the `fetch` stage writing `/out/VERSION.txt`).
- The image JRE major version is asserted in `container-structure-test.yaml` (e.g. `Temurin-25\.`); Renovate updates the `FROM` lines and this assertion together in one PR (`config:recommended` includes `workarounds:javaLTSVersions`, so only LTS Java releases are proposed: Paper and Velocity require Java 25, the current LTS, and the next is 29). Do the same by hand if changing the base image manually.

## CI (CircleCI)

- `.circleci/config.yml` is a dynamic-config setup workflow: `path-filtering` maps changed directories to pipeline parameters (`build-mj`, `build-mb`, `build-velocity`) so only touched images build.
- `.circleci/continue_config.yml` has two jobs, chosen by branch filters in the workflow:
  - `build` (`master` only, machine executor): the shared `buildx` command does a multi-arch build (`linux/arm64/v8,linux/amd64`, bedrock is amd64 only) pushing `:$VERSION-<pipeline#>`, runs container-structure-test against the pushed image, then pushes `:$VERSION` and `:latest`.
  - `branch-build` (every other branch, e.g. Renovate PRs): nothing is pushed. A matrix runs it once per architecture (`medium` = amd64, `arm.medium` = arm64) on the Docker orb's `docker` executor (`cimg/base:current`) with `setup_remote_docker`, so each build is native on its own remote engine. The `build-and-test` command uses the orb's `docker/build`, then runs container-structure-test against the local image. Bedrock is skipped on the arm64 run.
- Adding a new image requires a path-filter mapping in `config.yml` and a parameter plus `when` block in `continue_config.yml`.
- Dockerfiles use `# hadolint ignore=` comments where lint rules are intentionally skipped; follow that pattern rather than disabling hadolint.
