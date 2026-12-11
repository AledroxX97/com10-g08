#!/bin/bash
# /usr/local/sbin/supervision.sh · grupo 08
# Recolecta indicadores del servidor com10-g08 y los agrega a la bitácora.
LOG=/var/log/supervision.log
[ "$EUID" -ne 0 ] && { echo "Ejecute con sudo"; exit 1; }
echo "===== $(date '+%F %T') · $(hostname) =====" >> "$LOG"
echo "[1] Carga 1-5-15 min (nproc=$(nproc))" >> "$LOG"
cat /proc/loadavg >> "$LOG"
echo "[2] Memoria available" >> "$LOG"
free -m | awk '/^Mem:/ {print $7" MB"}' >> "$LOG"
echo "[3] Intercambio usado" >> "$LOG"
free -m | awk '/^Swap:/ {print $3" MB"}' >> "$LOG"
echo "[4] Uso de los sistemas de archivos" >> "$LOG"
df -h --output=target,pcent / /boot /boot/efi /var/log /srv/datos /srv/respaldo >> "$LOG"
echo "[5] Procesos de mayor CPU" >> "$LOG"
ps -eo pid,user,ni,%cpu,comm --sort=-%cpu | head -n 4 >> "$LOG"
echo "[6] Unidades fallidas y estado de ssh" >> "$LOG"
systemctl --failed --no-legend | wc -l >> "$LOG"
systemctl is-active ssh >> "$LOG"
echo "[7] Errores del registro desde el arranque" >> "$LOG"
journalctl -p err -b --no-pager -q | wc -l >> "$LOG"
echo "[8] Alerta del volumen de datos (crítico: 80 %)" >> "$LOG"
USO=$(df --output=pcent /srv/datos | tail -n 1 | tr -dc 0-9)
if [ "$USO" -ge 80 ]; then
  echo "ALERTA CRITICA: /srv/datos al ${USO}%" >> "$LOG"
else
  echo "OK: /srv/datos al ${USO}%" >> "$LOG"
fi
