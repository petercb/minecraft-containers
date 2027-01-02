# Velocity Proxy Server

Run a Minecraft [Velocity Proxy](https://papermc.io/software/velocity) server in
a container.

## Introduction

This Docker image packages a specific version of Velocity Proxy and allows it to
be configured by environment variables.

## Usage

```bash
docker run -d -p 25577:25577 --name minecraft petercb/velocity-proxy
```

## Environment Variables

JAVA_OPTS : Specify Java options, defaults to the flags PaperMC recommends for the bundled version
(fetched at build time), or a tuned set if it lists none

Heap size follows the container memory limit (50% max); set a limit, or it is taken from host RAM.

JAVA_OPTS_APPEND : Extra Java options added after `JAVA_OPTS`, without replacing its defaults. Empty by default.

JAR_FILE : Override the Jar file to run

## Breaking Changes

This container used to ship with some default plugins, it no longer does. You
are now expected to manage your plugins out of band.
