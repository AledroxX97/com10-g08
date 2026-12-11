#!/bin/bash
# Respaldo semanal - Grupo 08
# Servidor com10-g08

set -euo pipefail
umask 077

ORIGEN="/srv/datos"
DESTINO="/srv/respaldo"
FECHA=$(TZ=America/Bogota date +%Y%m%d_%H%M%S)
COPIA="$DESTINO/respaldo_${FECHA}.tar.gz"
LOG="/var/log/respaldo.log"

if [ "$EUID" -ne 0 ]; then
    echo "Ejecute con sudo"
    exit 1
fi

if ! mountpoint -q "$DESTINO"; then
    echo "ERROR: volumen de respaldo no montado"
    exit 1
fi

echo "===== $(TZ=America/Bogota date) =====" >> "$LOG"
echo "Servidor: $(hostname)" >> "$LOG"

# Crear copia conservando permisos y ACL
trap 'rm -f -- "${COPIA}.tmp"' EXIT

tar --acls --xattrs --numeric-owner \
    -czpf "${COPIA}.tmp" -C / srv/datos

# Comprobar integridad antes de conservarla
tar -tzf "${COPIA}.tmp" > /dev/null
mv -- "${COPIA}.tmp" "$COPIA"

echo "Copia creada: $COPIA" >> "$LOG"

# Conservar solamente las cuatro copias recientes
find "$DESTINO" -maxdepth 1 -type f \
    -name 'respaldo_*.tar.gz' \
    -printf '%f\n' | sort -r | tail -n +5 |
while IFS= read -r archivo; do
    rm -- "$DESTINO/$archivo"
    echo "Copia antigua eliminada: $archivo" >> "$LOG"
done

echo "Respaldo completado correctamente" >> "$LOG"
echo "Copia creada: $COPIA"
