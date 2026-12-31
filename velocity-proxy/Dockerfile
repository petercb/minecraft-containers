# syntax=docker/dockerfile:1

# The jar is platform independent, so fetch it on the build host rather than
# under emulation for each target platform.
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM alpine:3 AS fetch

# <velocity version>-<build>, tracked by Renovate (see renovate.json)
ARG VERSION=4.4.2-1

# hadolint ignore=DL3018
RUN apk add --no-cache curl jq

# Look up the build on the PaperMC Fill API, then download and verify the jar.
# The object hash that forms the download URL is resolved here, not hardcoded.
WORKDIR /out
RUN <<-EOF
    set -eu
    api="https://fill.papermc.io/v3/projects/velocity/versions/${VERSION%-*}/builds/${VERSION##*-}"
    ua="minecraft-containers (https://github.com/petercb/minecraft-containers)"
    curl -fsSL -A "${ua}" -o build.json "${api}"
    url="$(jq -r '.downloads["server:default"].url' build.json)"
    sha256="$(jq -r '.downloads["server:default"].checksums.sha256' build.json)"
    curl -fsSL -A "${ua}" -o velocity.jar "${url}"
    echo "${sha256}  velocity.jar" > velocity.jar.sha256
    sha256sum -c velocity.jar.sha256
    echo "core: ${VERSION}" > VERSION.txt
EOF

FROM eclipse-temurin:25-jre

COPY --from=fetch --chmod=444 /out/velocity.jar /velocity.jar
COPY --from=fetch /out/VERSION.txt /VERSION.txt

COPY entrypoint.sh /

EXPOSE 25577

USER 1000

WORKDIR /velocity

ENV JAVA_OPTS="-XX:+UseG1GC -XX:G1HeapRegionSize=4M -XX:+UnlockExperimentalVMOptions -XX:+AlwaysPreTouch -XX:MaxInlineLevel=15"

ENTRYPOINT ["/entrypoint.sh"]
