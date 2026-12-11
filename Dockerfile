FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive
ENV SURICATA_IFACE=auto

# Instalar paquetes base, suricata y suricata-update desde repositorios de Ubuntu 26.04
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    jq \
    iproute2 \
    suricata \
    suricata-update \
    && rm -rf /var/lib/apt/lists/*

# Respaldar la configuracion base generada por el paquete
RUN cp -r /etc/suricata /etc/suricata.default

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
