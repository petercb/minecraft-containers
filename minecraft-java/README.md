# Minecraft Java Server

Run a Minecraft Java Edition dedicated server in a container.

Currently using [PaperMC](https://papermc.io/)

## Introduction

This Docker image packages a specific version of the Minecraft server and allows it to be configured by environment variables.

## Usage

```bash
docker run -d -p 25565:25565 --name minecraft petercb/minecraft-java
```

## Environment Variables

JAVA_OPTS : Specify Java options, defaults to the flags PaperMC recommends for the bundled version (fetched at build time)

Heap size follows the container memory limit (75% max and initial); set a limit, or it is taken from host RAM.

JAVA_OPTS_APPEND : Extra Java options added after `JAVA_OPTS`, without replacing its defaults. Empty by default.

JAR_FILE : Override the Jar file to run

## Breaking Changes

This container used to ship with some default plugins, it no longer does. You are now expected to manage your plugins out of band.
