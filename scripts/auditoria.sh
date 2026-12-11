#!/bin/bash

set -euo pipefail
umask 077

LOG="/var/log/auditoria.log"

{
    echo "========================================"
    echo "AUDITORIA DE SEGURIDAD"
    echo "Fecha: $(TZ=America/Bogota date)"
    echo "Servidor: $(hostname)"
    echo "========================================"

    echo "1. Archivos con escritura para otros:"
    find /srv/datos -type f -perm -0002 | wc -l

    echo "2. Directorios con escritura para otros sin sticky:"
    find /srv/datos -type d -perm -0002 ! -perm -1000 | wc -l

    echo "3. Cuentas adicionales con UID 0:"
    getent passwd | awk -F: '$3 == 0 && $1 != "root"' | wc -l

    echo "4. Directorios de grupos sin setgid:"
    find /srv/datos/grupos -mindepth 1 -maxdepth 1 \
        -type d ! -perm -2000 | wc -l

    echo "========================================"
    echo ""

} >> "$LOG"
