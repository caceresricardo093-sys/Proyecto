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
