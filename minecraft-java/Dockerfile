# syntax=docker/dockerfile:1

# The jar is platform independent, so fetch it on the build host rather than
# under emulation for each target platform.
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM alpine:3 AS fetch

# <paper version>-<build>, tracked by Renovate (see renovate.json)
ARG VERSION=26.4.1-93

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
    # PaperMC's recommended JVM flags for this version; fall back to these when it lists none
    default_opts="-XX:+UseCompactObjectHeaders -XX:+AlwaysPreTouch -XX:+DisableExplicitGC -XX:+PerfDisableSharedMem -XX:+UnlockExperimentalVMOptions -XX:+UseG1GC -XX:G1HeapRegionSize=8M -XX:G1MaxNewSizePercent=40 -XX:G1MixedGCCountTarget=4 -XX:G1MixedGCLiveThresholdPercent=90 -XX:G1NewSizePercent=30 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:G1ReservePercent=20 -XX:InitiatingHeapOccupancyPercent=15 -XX:MaxTenuringThreshold=1 -XX:SurvivorRatio=32"
    curl -fsSL -A "${ua}" -o version.json "https://fill.papermc.io/v3/projects/paper/versions/${VERSION%-*}"
    opts="$(jq -r '.version.java.flags.recommended // [] | join(" ")' version.json)"
    # Heap sizing is not part of the recommended flags; size it from the container limit
    echo "${opts:-${default_opts}} -XX:MaxRAMPercentage=75 -XX:InitialRAMPercentage=75" > java-opts.txt
EOF

FROM eclipse-temurin:25-jre

COPY --from=fetch --chmod=444 /out/minecraft.jar /minecraft.jar
COPY --from=fetch /out/VERSION.txt /VERSION.txt
COPY --from=fetch /out/java-opts.txt /java-opts.txt

EXPOSE 25565
EXPOSE 25575

COPY entrypoint.sh /

USER 1000

WORKDIR /minecraft

ENTRYPOINT ["/entrypoint.sh"]
CMD ["--nogui"]
