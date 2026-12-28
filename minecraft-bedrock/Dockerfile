# syntax=docker/dockerfile:1

# hadolint ignore=DL3006
FROM cgr.dev/chainguard/wolfi-base AS build

WORKDIR /tmp

# Download Bedrock server, version tracked by Renovate (see renovate.json)
ARG VERSION=1.26.71.1
ADD https://www.minecraft.net/bedrockdedicatedserver/bin-linux/bedrock-server-${VERSION}.zip server.zip

# Install unzip
# hadolint ignore=DL3018
RUN apk add --no-cache unzip

# Extract bedrock server
WORKDIR /bedrock
RUN <<-EOF
    unzip /tmp/server.zip
    chmod 555 bedrock_server
    rm -f ./*.debug
    mkdir -p worlds
    chown -R nonroot:nonroot server.properties worlds
    echo "core: ${VERSION}" > /VERSION.txt
EOF


FROM itzg/set-property:0.1.1 AS set-property

## Runtime
# hadolint ignore=DL3006
FROM cgr.dev/chainguard/wolfi-base AS runtime

# Add set-property bin
COPY --from=set-property /set-property /bin/set-property

COPY --chmod=555 entrypoint.sh /entrypoint.sh
COPY --chmod=444 property-definitions.json /etc/bds-property-definitions.json
COPY --from=build /bedrock /bedrock
COPY --from=build /VERSION.txt /VERSION.txt

# hadolint ignore=DL3018
RUN <<-EOF
    apk add --no-cache libcurl4
EOF

EXPOSE 19132/udp

USER nonroot

VOLUME /bedrock/worlds

WORKDIR /bedrock
ENV LD_LIBRARY_PATH=/bedrock

ENTRYPOINT [ "/entrypoint.sh" ]
