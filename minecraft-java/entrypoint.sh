#!/bin/sh

echo "Running in $(pwd)"
echo "Accepting the EULA"
echo "eula=true" > eula.txt

# Unset means the image default; set-but-empty means no flags
JAVA_OPTS="${JAVA_OPTS-$(cat /java-opts.txt)}"

command="java ${JAVA_OPTS:-} ${JAVA_OPTS_APPEND:-} -jar ${JAR_FILE:-/minecraft.jar} $*"

echo "Running: '${command}'"
exec ${command}
