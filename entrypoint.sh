#!/bin/bash
set -e
if [ ! -f /etc/suricata/suricata.yaml ]; then
  echo "[INIT] Copiando configuracion base a /etc/suricata..."
  cp -r /etc/suricata.default/* /etc/suricata/
fi
IFACE="${SURICATA_IFACE:-auto}"
if [ "$IFACE" = "auto" ]; then
  IFACE=$(ip -o link show up | awk -F": " '$2 !~ /^(lo|docker|br-|veth)/ {print $2; exit}')
fi
if [ "${SURICATA_MODE}" = "ips" ]; then
  echo "[INFO] Suricata en modo IPS (NFQUEUE ${SURICATA_NFQ:-0})"
  exec suricata -c /etc/suricata/suricata.yaml -q "${SURICATA_NFQ:-0}"
else
  echo "[INFO] Suricata en modo IDS, interfaz: $IFACE"
  exec suricata -c /etc/suricata/suricata.yaml -i "$IFACE"
fi
