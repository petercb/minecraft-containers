# Velocity Proxy Server

Run a Minecraft [Velocity Proxy](https://papermc.io/software/velocity) server in
a container.

## Introduction

This Docker image packages a specific version of Velocity Proxy and allows it to
be configured by environment variables.

## Usage

```bash
docker run -d -p 25577:25577 --memory 1g --name minecraft petercb/velocity-proxy
```

## Memory limit (required)

Always run this container with a memory limit (`--memory 1g` in Docker,
`resources.limits.memory` in Kubernetes).

The JVM heap is sized as a percentage of the memory it sees, not a fixed size
(`-XX:MaxRAMPercentage=50`). With a limit, that is the container's limit.
Without one, the JVM sees the whole host or node, so it takes 50% of *that*
instead, far more than a proxy needs.

Velocity keeps most of its memory outside the heap (network buffers), so the
heap is capped at half of the limit. To use a fixed size instead, set
`-Xms`/`-Xmx` in `JAVA_OPTS_APPEND` (later flags win).

## Environment Variables

JAVA_OPTS : Specify Java options, defaults to the flags PaperMC recommends for the bundled version
(fetched at build time), or a tuned set if it lists none

JAVA_OPTS_APPEND : Extra Java options added after `JAVA_OPTS`, without replacing its defaults. Empty by default.

JAR_FILE : Override the Jar file to run

## Breaking Changes

This container used to ship with some default plugins, it no longer does. You
are now expected to manage your plugins out of band.
