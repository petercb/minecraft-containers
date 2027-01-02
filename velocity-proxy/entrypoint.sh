#!/bin/sh

echo "Running in $(pwd)"

# Unset means the image default; set-but-empty means no flags
JAVA_OPTS="${JAVA_OPTS-$(cat /java-opts.txt)}"

command="java ${JAVA_OPTS:-} ${JAVA_OPTS_APPEND:-} -jar ${JAR_FILE:-/velocity.jar} $*"

echo "Running: '${command}'"
exec ${command}
