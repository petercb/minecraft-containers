# Minecraft Java Server

Run a Minecraft Java Edition dedicated server in a container.

Currently using [PaperMC](https://papermc.io/)

## Introduction

This Docker image packages a specific version of the Minecraft server and allows it to be configured by environment variables.

## Usage

```bash
docker run -d -p 25565:25565 --memory 4g --name minecraft petercb/minecraft-java
```

## Memory limit (required)

Always run this container with a memory limit (`--memory 4g` in Docker, `resources.limits.memory` in Kubernetes).

The JVM heap is sized as a percentage of the memory it sees, not a fixed size
(`-XX:MaxRAMPercentage=75 -XX:InitialRAMPercentage=75`). With a limit, that is
the container's limit. Without one, the JVM sees the whole host or node, so it
takes 75% of *that* instead. The default flags include `-XX:+AlwaysPreTouch`, so
the whole heap is committed at startup, which can starve other workloads or get
the container OOM-killed.

The initial size equals the maximum to avoid heap resizing pauses. The remaining
25% is left for memory outside the heap (network buffers, metaspace, JIT code,
thread stacks), so don't raise the percentage much above 75.

To use a fixed size instead, set `-Xms`/`-Xmx` in `JAVA_OPTS_APPEND` (later flags win).

## Environment Variables

JAVA_OPTS : Specify Java options, defaults to the flags PaperMC recommends for the bundled version (fetched at build time)

JAVA_OPTS_APPEND : Extra Java options added after `JAVA_OPTS`, without replacing its defaults. Empty by default.

JAR_FILE : Override the Jar file to run

## Breaking Changes

This container used to ship with some default plugins, it no longer does. You are now expected to manage your plugins out of band.
