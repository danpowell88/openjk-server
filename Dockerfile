# Star Wars Jedi Knight: Jedi Academy multiplayer dedicated server: OpenJK built from source.
# No game data is included.
ARG OPENJK_REF=master

FROM debian:trixie-slim AS build
ARG OPENJK_REF
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates git cmake make gcc g++ libc6-dev zlib1g-dev libjpeg-dev libpng-dev && \
    rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "${OPENJK_REF}" https://github.com/JACoders/OpenJK.git /src/openjk
WORKDIR /src/openjk/build
RUN cmake .. -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/out \
      -DBuildPortableVersion=ON -DBuildMPDed=ON -DBuildMPGame=ON \
      -DBuildMPEngine=OFF -DBuildMPRdVanilla=OFF -DBuildMPRend2=OFF -DBuildMPCGame=OFF -DBuildMPUI=OFF \
      -DBuildSPEngine=OFF -DBuildSPGame=OFF -DBuildSPRdVanilla=OFF && \
    make -j"$(nproc)" && make install && find /out -type f | sort

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="Jedi Academy server (OpenJK)" \
      org.opencontainers.image.source="https://github.com/danpowell88/openjk-server"
RUN apt-get update && apt-get install -y --no-install-recommends zlib1g && rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /home/ja -s /usr/sbin/nologin ja && mkdir -p /ja && chown ja:ja /ja
COPY --from=build /out /opt/openjk
COPY entrypoint.sh server.cfg /opt/
RUN chmod 755 /opt/entrypoint.sh
ENV PORT=29070 \
    HOSTNAME="Jedi Academy" \
    GAMETYPE=0 \
    START_MAP=mp/ffa3 \
    MAXCLIENTS=16 \
    EXTRA_ARGS=""
# /ja: home path (configs, logs) - persisted. /gamedata/base: read-only retail GameData/base folder.
VOLUME ["/ja"]
USER ja
EXPOSE 29070/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
