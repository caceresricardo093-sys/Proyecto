# Suricata en Docker

Despliegue de Suricata (IDS) en contenedor Docker para laboratorio SOC.

## Uso

    docker compose up -d --build

## Estructura

- `Dockerfile`: imagen de Suricata
- `docker-compose.yml`: orquestación del contenedor
- `entrypoint.sh`: script de arranque
- `config/`: configuración de Suricata
- `rules/`: reglas personalizadas
