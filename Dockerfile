# Build : docker build -t ludix0/soulmask:latest .
FROM cm2network/steamcmd:root

# lib32gcc-s1 et lib32stdc++6 sont déjà présents dans l'image de base, ne pas les réinstaller.
# libcurl4 est requis par le crash handler (Sentry) embarqué dans les jeux Unreal Engine.
RUN apt-get update && apt-get install -y --no-install-recommends \
    gosu \
    libcurl4 \
    && rm -rf /var/lib/apt/lists/*

ENV SERVER_DIR="/home/steam/soulmask_server"
ENV SAVE_DIR="/home/steam/soulmask_server/WS/Saved"

COPY --chown=steam:steam start_server.sh /home/steam/start_server.sh
RUN chmod +x /home/steam/start_server.sh

WORKDIR /home/steam

# Ports officiels et fixes de Soulmask (documentation uniquement — docker-compose publie réellement)
EXPOSE 8777/udp 27015/udp

ENTRYPOINT ["/home/steam/start_server.sh"]
