# syntax=docker/dockerfile:1

# The jar is platform independent, so fetch it on the build host rather than
# under emulation for each target platform.
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM alpine:3 AS fetch

# <paper version>-<build>, tracked by Renovate (see renovate.json)
ARG VERSION=26.4.1-102

# hadolint ignore=DL3018
RUN apk add --no-cache curl jq

# Look up the build on the PaperMC Fill API, then download and verify the jar.
# The object hash that forms the download URL is resolved here, not hardcoded.
WORKDIR /out
RUN <<-EOF
    set -eu
    api="https://fill.papermc.io/v3/projects/paper/versions/${VERSION%-*}/builds/${VERSION##*-}"
    ua="minecraft-containers (https://github.com/petercb/minecraft-containers)"
    curl -fsSL -A "${ua}" -o build.json "${api}"
    url="$(jq -r '.downloads["server:default"].url' build.json)"
    sha256="$(jq -r '.downloads["server:default"].checksums.sha256' build.json)"
    curl -fsSL -A "${ua}" -o minecraft.jar "${url}"
    echo "${sha256}  minecraft.jar" > minecraft.jar.sha256
    sha256sum -c minecraft.jar.sha256
    echo "core: ${VERSION}" > VERSION.txt
EOF

FROM eclipse-temurin:25-jre

COPY --from=fetch --chmod=444 /out/minecraft.jar /minecraft.jar
COPY --from=fetch /out/VERSION.txt /VERSION.txt

EXPOSE 25565
EXPOSE 25575

COPY entrypoint.sh /

USER 1000

WORKDIR /minecraft

ENV JAVA_OPTS="-XX:+AlwaysPreTouch -XX:+DisableExplicitGC -XX:+PerfDisableSharedMem -XX:+UnlockExperimentalVMOptions -XX:+UseG1GC -XX:G1HeapRegionSize=8M -XX:G1HeapWastePercent=5 -XX:G1MaxNewSizePercent=40 -XX:G1MixedGCCountTarget=4 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1NewSizePercent=30 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:G1ReservePercent=20 -XX:InitiatingHeapOccupancyPercent=15 -XX:MaxGCPauseMillis=200 -XX:MaxTenuringThreshold=1 -XX:SurvivorRatio=32 -Dusing.aikars.flags=https://mcflags.emc.gs -Daikars.new.flags=true"

ENTRYPOINT ["/entrypoint.sh"]
CMD ["--nogui"]
