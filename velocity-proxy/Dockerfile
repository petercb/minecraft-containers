# syntax=docker/dockerfile:1

FROM amazoncorretto:26-alpine

ARG VELOCITY_VERSION=4.4.1
ARG BUILD_ID=1
ARG VERSION="${VELOCITY_VERSION}-${BUILD_ID}"
ARG UUID="b42e65870c967e066c4ec464fcebfa115658facb676e0cce6077116b094e0b78"

ADD --chmod=444 https://fill-data.papermc.io/v1/objects/${UUID}/velocity-${VELOCITY_VERSION}-${BUILD_ID}.jar /velocity.jar

COPY entrypoint.sh /

RUN echo "core: ${VERSION}" > /VERSION.txt

EXPOSE 25577

USER 1000

WORKDIR /velocity

ENV JAVA_OPTS="-XX:+UseG1GC -XX:G1HeapRegionSize=4M -XX:+UnlockExperimentalVMOptions -XX:+ParallelRefProcEnabled -XX:+AlwaysPreTouch -XX:MaxInlineLevel=15"

ENTRYPOINT ["/entrypoint.sh"]
