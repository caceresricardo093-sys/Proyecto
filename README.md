Reto 3 – Tráfico fantasma | Atlántico Logistics (Colón)

Proyecto: Istmo SOC – Técnicas de Seguridad Informática I (EID1067)
Especialidad: Red (Suricata IDS/IPS + FortiGate) · NIST CSF 2.0: Detectar, Responder
Stack: FortiGate-VM64 (FortiOS 8.0.1) · Suricata 8.0.3 · Wazuh 4.9.0 (ambos en Docker) · WIN-SRV22 · Kali Linux

1. Contexto y objetivos

Una naviera de la Zona Libre de Colón nota que el ancho de banda sube cada noche a las 3:00 a.m. El firewall dejó pasar al atacante y TI no ve lo que ocurre dentro de la red.

Reto: detectar las tres etapas de una intrusión (reconocimiento, movimiento lateral y C2) y bloquear al menos una automáticamente.

Suricata con Emerging Threats Open sobre la LAN y eve.json hacia Wazuh.
Al menos 5 reglas Suricata propias.
Correlacionar en Wazuh alertas de Suricata con logs del FortiGate.
Bloqueo automático o modo IPS en línea.
Analizar un PCAP y reconstruir la línea de tiempo (MTTD/MTTR).
#	Estado
1	Cumplido: 69 602 reglas ET Open cargadas, eve.json leído por Wazuh
2	Cumplido: las 5 firmas generaron alerta
3	Parcial: el syslog del FortiGate llega a Wazuh
4	Parcial avanzado: IPS NFQUEUE activo, regla 1 en drop, bloqueos registrados
5	Parcial: MTTD en modo IDS medido; MTTR en IPS pendiente

2. Arquitectura
   Kali (WAN, 192.168.198.0/24)
   │  Nmap, SMB, HTTP
   ▼
FortiGate-VM64  (port1 WAN · port2 LAN 192.168.10.1)
   │  VIP + NAT disable     └── syslog UDP 514 ──┐
   ▼                                              ▼
LAN 192.168.10.0/24 ──┬── UBU-SOC 192.168.10.10 (Suricata + Wazuh en Docker)
                      └── WIN-SRV22 192.168.10.20 (Agente Wazuh 4.9.0)

 Con nat disable en la política WAN→LAN, Suricata ve la IP real de Kali. El VIP de la Ubuntu se traduce a 192.168.10.10, por eso en el PCAP aparece esa IP aunque Kali haya atacado el VIP.
 La licencia de evaluación limita a 3 políticas: se usó una sola con ambos VIP como destino.
Redes host-only aisladas: ningún ataque sale hacia terceros.

3. Suricata en Docker (objetivo 1)
   # docker-compose.yml
services:
  suricata:
    build:
      context: .
      dockerfile: Dockerfile
    image: local/suricata:ubuntu2604
    container_name: suricata-ids
    restart: unless-stopped
    network_mode: host
    environment:
      SURICATA_IFACE: ens37
    cap_add: [NET_ADMIN, NET_RAW, SYS_NICE]
    volumes:
      - ./config:/etc/suricata
      - ./rules:/var/lib/suricata
      - ./logs:/var/log/suricata
      
docker-compose.yml de Suricata
cd ~/SOC/suricata-docker
docker compose up -d --build
docker logs -f suricata-ids

# Reglas Emerging Threats Open
docker exec suricata-ids suricata-update
docker exec suricata-ids suricatasc -c reload-rules

# Validar configuración tras cualquier cambio
docker exec suricata-ids suricata -T -c /etc/suricata/suricata.yaml
docker restart suricata-ids
sudo tail -n 10 ~/SOC/suricata-docker/logs/eve.json
cd ~/SOC/wazuh-manager/repo/single-node
docker compose -f generate-indexer-certs.yml run --rm generator   # certificados locales, no se publican
docker compose up -d
docker compose ps
docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-control status

4. Wazuh e integración con Suricata
   cd ~/SOC/wazuh-manager/repo/single-node
docker compose -f generate-indexer-certs.yml run --rm generator   # certificados locales, no se publican
docker compose up -d
docker compose ps
docker exec single-node-wazuh.manager-1 /var/ossec/bin/wazuh-control status

