---
title: Manual de administración y seguridad del servidor
---

# COM10 · Entrega 3 · Grupo 08

Institución Universitaria de Barranquilla · 2026-III

**Daniel Henriquez Navas** · [AledroxX97](https://github.com/AledroxX97)

Caso: Colegio Colsamiro, sala P2-2. Servidor com10-g08, Ubuntu Server 26.04.1 LTS.

[Repositorio](https://github.com/AledroxX97/com10-g08) · [Manual](https://aledroxx97.github.io/com10-g08/)

## 0 · Continuidad   C1

### E1 · Evidencia de consola
[Archivo de evidencia](evidencias/E1.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 18:07:48 -05
admcom10@com10-g08:~$ hostnamectl; uptime; df -hT
 Static hostname: com10-g08
       Icon name: computer-vm
         Chassis: vm 🖴
      Machine ID: c54b49f7055d479a9821e45535430a3f
         Boot ID: eb67ab56994a488ba57eba1c456564c5
  Virtualization: oracle
Operating System: Ubuntu 26.04.1 LTS
          Kernel: Linux 7.0.0-38-generic
    Architecture: x86-64
 Hardware Vendor: innotek GmbH
  Hardware Model: VirtualBox
Hardware Version: 1.2
Firmware Version: VirtualBox
   Firmware Date: Fri 2006-12-01
    Firmware Age: 20y 1w 2d
 23:08:01 up 16 min,  1 user,  load average: 0,03, 0,03, 0,02
Filesystem                     Type      Size  Used Avail Use% Mounted on
tmpfs                          tmpfs     542M  1,2M  540M   1% /run
/dev/mapper/vg_sys-lv--root    ext4      6,4G  3,1G  2,9G  52% /
tmpfs                          tmpfs     1,4G     0  1,4G   0% /dev/shm
efivarfs                       efivarfs  256K   66K  186K  27% /sys/firmware/efi/efivars
none                           tmpfs     1,0M     0  1,0M   0% /run/credentials/systemd-journald.service
none                           tmpfs     1,0M     0  1,0M   0% /run/credentials/systemd-resolved.service
/dev/sda2                      ext4      974M  101M  806M  12% /boot
/dev/sda1                      vfat      619M  6,4M  613M   2% /boot/efi
tmpfs                          tmpfs     1,4G     0  1,4G   0% /tmp
/dev/mapper/vg_sys-lv--log     ext4      2,0G   94M  1,7G   6% /var/log
/dev/mapper/vg_datos-lv--datos ext4       48G  2,2M   46G   1% /srv/datos
/dev/mapper/vg_resp-lv--resp   ext4      115G  2,1M  109G   1% /srv/respaldo
none                           tmpfs     1,0M     0  1,0M   0% /run/credentials/systemd-networkd.service
none                           tmpfs     1,0M     0  1,0M   0% /run/credentials/getty@tty1.service
tmpfs                          tmpfs     271M  8,0K  271M   1% /run/user/1000
```

| OBSERVACIÓN DE LA ENTREGA 2 | CORRECCIÓN O JUSTIFICACIÓN | SECCIÓN |
| --- | --- | --- |
| Sin observaciones del docente. | Se verificó la continuidad del servidor original, conservando el sistema operativo y el particionado de las entregas anteriores. | 0 |

El servidor com10-g08 conserva tres discos virtuales de 13, 49 y 117 GB, con UEFI y LVM. El sistema dispone de raíz de 6,5 GB, registros de 2 GB, intercambio de 3 GB, /boot de 1 GB y partición EFI. Los datos y respaldos se montan en /srv/datos y /srv/respaldo. La supervisión diaria revisa carga, memoria, discos y SSH; semanalmente se revisan cuotas, errores y respaldos. Los umbrales de ocupación son 70 % (atención) y 80 % (crítico); carga 1 y 2; memoria disponible inferior a 1000 y 500 MB. Manual publicado: https://aledroxx97.github.io/com10-g08/.

## 1 · Plan de seguridad   C2 · RA3 CE1

Controles de seguridad definidos para el servidor com10-g08 y los clientes Windows de la sala P2-2. Cada control incluye una verificación y el resultado esperado para comprobar su cumplimiento.

| ÁMBITO | RIESGO | PRINCIPIO | CONTROL | VERIFICACIÓN Y RESULTADO |
| --- | --- | --- | --- | --- |
| Cuentas y grupos | Acceso indebido | Mínimo privilegio | Grupos por función | getent group; id: membresía correcta |
| Directorios del diseño | Escritura ajena | Mínimo privilegio | Setgid y ACL de acceso y defecto | getfacl: grupo escritor y lector; V1–V3 |
| Directorio común | Borrado ajeno | Integridad | Modo 1777, sticky bit | ls -ld: drwxrwxrwt; V4 |
| Privilegios (sudo) | Elevación indebida | Separación de funciones | Solo administradores en sudo | sudo -l -U cuenta: denegado para usuario normal |
| Acceso remoto (SSH) | Acceso directo root | Mínimo privilegio | PermitRootLogin no | sshd -T: permitrootlogin no |
| Contraseñas | Credenciales antiguas | Autenticación | Vigencia máxima de 90 días | chage -l: máximo 90 |
| Auditoría y registro | Cambios inseguros | Trazabilidad | Auditoría periódica y bitácora | tail /var/log/auditoria.log: cuatro conteos en 0 tras corregir |
| Respaldo | Pérdida de datos | Disponibilidad | tar con ACL y retención | diff -r: sin diferencias; getfacl: ACL conservadas |
| Clientes Windows (GPO) | Cambios no autorizados | Defensa en profundidad | Restricciones por UO y grupo | gpresult /r /scope user: interpretar GPO reales |

## 2 · Cuentas, grupos y permisos heredados   C3 · RA3 CE2 · CE3

| DIRECTORIO | PROPIETARIO : GRUPO | MODO | ACL DE ACCESO | ACL POR DEFECTO | QUIÉN ESCRIBE |
| --- | --- | --- | --- | --- | --- |
| /srv/datos/material | doc.lopez:estudiantes | 2750 | Grupo rx | Grupo rx | Docente |
| /srv/datos/entregas | doc.lopez:estudiantes | 3730 | Grupo wx | Docentes rx, grupo --- | Estudiantes y docente |
| /srv/datos/grupos/g01 a g15 | admcom10:gNN | 2770 | Docentes rx | Grupo rwx, docentes rx | Miembros del grupo y propietario |
| /srv/datos/personal | root:root | 0755 | Sin ACL extendida | Ninguna | Root |
| Carpetas personales | Usuario:grupo correspondiente | 0700 | Acceso exclusivo | Ninguna | Propietario |
| /srv/datos/comun | root:root | 1777 | Acceso general rwx | Ninguna | Todos, con sticky bit |

### E2 · Evidencia de consola
[Archivo de evidencia](evidencias/E2.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 18:30:25 -05
admcom10@com10-g08:~$ getent group estudiantes docentes sudo svc_respaldo
estudiantes:x:1001:admcom10
docentes:x:1002:admcom10
sudo:x:27:admcom10
svc_respaldo:x:983:
admcom10@com10-g08:~$ getent group g{01..15}
g01:x:1003:est.perez,est.gomez
g02:x:1004:
g03:x:1005:
g04:x:1006:
g05:x:1007:
g06:x:1008:
g07:x:1009:
g08:x:1010:
g09:x:1011:
g10:x:1012:
g11:x:1013:
g12:x:1014:
g13:x:1015:
g14:x:1016:
g15:x:1017:
admcom10@com10-g08:~$ id admcom10
uid=1000(admcom10) gid=1000(admcom10) groups=1000(admcom10),4(adm),24(cdrom),27(sudo),30(dip),46(plugdev),100(users),101(lxd),1001(estudiantes),1002(docentes)
admcom10@com10-g08:~$ id doc.lopez
uid=1001(doc.lopez) gid=1002(docentes) groups=1002(docentes)
admcom10@com10-g08:~$ id est.perez
uid=1002(est.perez) gid=1001(estudiantes) groups=1001(estudiantes),1003(g01)
admcom10@com10-g08:~$ id est.gomez
uid=1003(est.gomez) gid=1001(estudiantes) groups=1001(estudiantes),1003(g01)
admcom10@com10-g08:~$ id svc_respaldo
uid=999(svc_respaldo) gid=983(svc_respaldo) groups=983(svc_respaldo)
```

### E3 · Evidencia de consola
[Archivo de evidencia](evidencias/E3.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 18:31:38 -05
admcom10@com10-g08:~$ ls -ld /srv/datos/*
-rw-------   1 root      root         7168 Nov 21 19:33 /srv/datos/aquota.user
drwxrwxrwt   2 root      root         4096 Dec 10 23:27 /srv/datos/comun
drwx-ws--T+  2 doc.lopez estudiantes  4096 Oct 16 22:29 /srv/datos/entregas
drwxr-xr-x  17 root      root         4096 Oct 16 22:30 /srv/datos/grupos
drwx------   2 root      root        16384 Oct 16 21:07 /srv/datos/lost+found
drwxr-s---+  2 doc.lopez estudiantes  4096 Oct 16 22:28 /srv/datos/material
drwxr-xr-x   5 root      root         4096 Oct 16 22:33 /srv/datos/personal
admcom10@com10-g08:~$ ls -ld /srv/datos/grupos/*
drwxrws---+               2 admcom10 g01 4096 Dec 10 23:25 /srv/datos/grupos/g01
drwxrws---+               2 admcom10 g02 4096 Oct 16 22:30 /srv/datos/grupos/g02
drwxrws---+               2 admcom10 g03 4096 Oct 16 22:30 /srv/datos/grupos/g03
drwxrws---+               2 admcom10 g04 4096 Oct 16 22:30 /srv/datos/grupos/g04
drwxrws---+               2 admcom10 g05 4096 Oct 16 22:30 /srv/datos/grupos/g05
drwxrws---+               2 admcom10 g06 4096 Oct 16 22:30 /srv/datos/grupos/g06
drwxrws---+               2 admcom10 g07 4096 Oct 16 22:30 /srv/datos/grupos/g07
drwxrws---+               2 admcom10 g08 4096 Oct 16 22:30 /srv/datos/grupos/g08
drwxrws---+               2 admcom10 g09 4096 Oct 16 22:30 /srv/datos/grupos/g09
drwxrws---+               2 admcom10 g10 4096 Oct 16 22:30 /srv/datos/grupos/g10
drwxrws---+               2 admcom10 g11 4096 Oct 16 22:30 /srv/datos/grupos/g11
drwxrws---+               2 admcom10 g12 4096 Oct 16 22:30 /srv/datos/grupos/g12
drwxrws---+               2 admcom10 g13 4096 Oct 16 22:30 /srv/datos/grupos/g13
drwxrws---+               2 admcom10 g14 4096 Oct 16 22:30 /srv/datos/grupos/g14
drwxrws---+               2 admcom10 g15 4096 Oct 16 22:30 /srv/datos/grupos/g15
admcom10@com10-g08:~$ sudo ls -ld /srv/datos/personal/*
drwx------ 2 doc.lopez docentes    4096 Oct 16 22:33 /srv/datos/personal/doc.lopez
drwx------ 2 est.gomez estudiantes 4096 Oct 16 22:33 /srv/datos/personal/est.gomez
drwx------ 2 est.perez estudiantes 4096 Nov 21 19:12 /srv/datos/personal/est.perez
admcom10@com10-g08:~$ sudo getfacl -p /srv/datos/grupos/g01 /srv/datos/material /srv/datos/entregas /srv/datos/comun
# file: /srv/datos/grupos/g01
# owner: admcom10
# group: g01
# flags: -s-
user::rwx
group::rwx
group:docentes:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:docentes:r-x
default:mask::rwx
default:other::---

# file: /srv/datos/material
# owner: doc.lopez
# group: estudiantes
# flags: -s-
user::rwx
group::r-x
other::---
default:user::rwx
default:group::r-x
default:other::---

# file: /srv/datos/entregas
# owner: doc.lopez
# group: estudiantes
# flags: -st
user::rwx
group::-wx
other::---
default:user::rwx
default:group::---
default:group:docentes:r-x
default:mask::r-x
default:other::---

# file: /srv/datos/comun
# owner: root
# group: root
# flags: --t
user::rwx
group::rwx
other::rwx
```

| VER. | PREVISTO | OBSERVADO (SALIDA COPIADA) | CUMPLE |
| --- | --- | --- | --- |
| V1 | Estudiante ajeno al grupo no puede escribir. | bash: line 1: /srv/datos/grupos/g02/v1_1796945537.txt: Permission denied Código de salida: 1 | Sí |
| V2 | Herencia del grupo y escritura con umask 0022. | -rw-rw----+ 1 est.perez g01 5 Dec 10 23:25 /srv/datos/grupos/g01/informe.txt | Sí |
| V3 | Docente puede leer, pero no escribir. | dato / Código de lectura: 0 / Permission denied / Código de escritura: 1 | Sí |
| V4 | Sticky bit impide eliminar archivos ajenos. | Operation not permitted / Código de salida: 1 | Sí |

## 3 · Privilegios, acceso remoto y contraseñas   C4 · RA3 CE2

La administración del servidor se encuentra restringida a la cuenta admcom10 mediante el grupo sudo. Se deshabilitó el acceso remoto directo de root mediante SSH y se estableció una vigencia máxima de 90 días para las contraseñas de las cuentas de usuarios.

| CONTROL | ORDEN APLICADA | VALOR ANTES | VALOR DESPUÉS |
| --- | --- | --- | --- |
| Grupo de administración | getent group sudo y sudo -l -U | Solo admcom10 | Solo admcom10. Se conserva. |
| PermitRootLogin | Configuración en /etc/ssh/sshd_config.d/10-seguridad.conf | prohibit-password | no |
| Vigencia de contraseñas | Modificación de login.defs y chage -M 90 | 99999 días | 90 días |

### E4 · Evidencia de consola
[Archivo de evidencia](evidencias/E4.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 18:54:24 -05
admcom10@com10-g08:~$ getent group sudo
sudo:x:27:admcom10
admcom10@com10-g08:~$ sudo -l -U admcom10
User admcom10 may run the following commands on com10-g08:
    (ALL : ALL) ALL
admcom10@com10-g08:~$ sudo -l -U est.perez
User est.perez is not allowed to run sudo on com10-g08.
admcom10@com10-g08:~$ sudo -l -U est.gomez
User est.gomez is not allowed to run sudo on com10-g08.
admcom10@com10-g08:~$ sudo -l -U doc.lopez
User doc.lopez is not allowed to run sudo on com10-g08.
admcom10@com10-g08:~$ sudo -l -U svc_respaldo
User svc_respaldo is not allowed to run sudo on com10-g08.
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 18:55:06 -05
admcom10@com10-g08:~$ sudo cat /etc/ssh/sshd_config.d/10-seguridad.conf
PermitRootLogin no
admcom10@com10-g08:~$ sudo sshd -t
admcom10@com10-g08:~$ sudo sshd -T | grep -Ei 'permitrootlogin|passwordauthentication'
permitrootlogin no
passwordauthentication yes
admcom10@com10-g08:~$ sudo systemctl is-active ssh
active
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 18:55:35 -05
admcom10@com10-g08:~$ grep -E '^PASS_(MAX_DAYS|MIN_DAYS|WARN_AGE)' /etc/login.defs
PASS_MAX_DAYS   90
PASS_MIN_DAYS   0
PASS_WARN_AGE   7
admcom10@com10-g08:~$ sudo chage -l admcom10
Último cambio de contraseña                                     : nov 21, 2026
La contraseña caduca                                    : feb 19, 2027
Contraseña inactiva                                     : nunca
La cuenta caduca                                                : nunca
Número de días mínimo entre cambio de contraseña                : 0
Número de días máximo entre cambio de contraseña                : 90
Número de días de aviso antes de que caduque la contraseña      : 7
admcom10@com10-g08:~$ sudo chage -l doc.lopez
Último cambio de contraseña                                     : oct 16, 2026
La contraseña caduca                                    : ene 14, 2027
Contraseña inactiva                                     : nunca
La cuenta caduca                                                : nunca
Número de días mínimo entre cambio de contraseña                : 0
Número de días máximo entre cambio de contraseña                : 90
Número de días de aviso antes de que caduque la contraseña      : 7
admcom10@com10-g08:~$ sudo chage -l est.perez
Último cambio de contraseña                                     : oct 16, 2026
La contraseña caduca                                    : ene 14, 2027
Contraseña inactiva                                     : nunca
La cuenta caduca                                                : nunca
Número de días mínimo entre cambio de contraseña                : 0
Número de días máximo entre cambio de contraseña                : 90
Número de días de aviso antes de que caduque la contraseña      : 7
admcom10@com10-g08:~$ sudo chage -l est.gomez
Último cambio de contraseña                                     : oct 16, 2026
La contraseña caduca                                    : ene 14, 2027
Contraseña inactiva                                     : nunca
La cuenta caduca                                                : nunca
Número de días mínimo entre cambio de contraseña                : 0
Número de días máximo entre cambio de contraseña                : 90
Número de días de aviso antes de que caduque la contraseña      : 7
```

## 4 · Auditoría y supervisión   C5 · RA3 CE3 · RA2 CE2

### Script auditoria
[Archivo Bash](scripts/auditoria.sh)

```bash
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
```

[Script de supervisión](scripts/supervision.sh)

| HALLAZGO CREADO A PROPÓSITO | CONSULTA QUE LO DETECTA | CORRECCIÓN APLICADA | RESULTADO FINAL |
| --- | --- | --- | --- |
| Archivo auditoria_prueba.txt con permisos 666. | Archivos con escritura para otros. | chmod o-w /srv/datos/auditoria_prueba.txt, quedando en modo 664. | Las cuatro consultas devolvieron 0. |

### E5 · Evidencia de consola
[Archivo de evidencia](evidencias/E5.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:00:33 -05
admcom10@com10-g08:~$ sudo bash /usr/local/sbin/auditoria.sh
admcom10@com10-g08:~$ sudo tail -n 30 /var/log/auditoria.log
========================================
AUDITORIA DE SEGURIDAD
Fecha: jue 10 dic 2026 19:00:38 -05
Servidor: com10-g08
========================================
1. Archivos con escritura para otros:
0
2. Directorios con escritura para otros sin sticky:
0
3. Cuentas adicionales con UID 0:
0
4. Directorios de grupos sin setgid:
0
========================================

admcom10@com10-g08:~$ sudo touch /srv/datos/auditoria_prueba.txt
admcom10@com10-g08:~$ sudo chmod 666 /srv/datos/auditoria_prueba.txt
admcom10@com10-g08:~$ ls -l /srv/datos/auditoria_prueba.txt
-rw-rw-rw- 1 root root 0 Dec 11 00:01 /srv/datos/auditoria_prueba.txt
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:01:36 -05
admcom10@com10-g08:~$ sudo bash /usr/local/sbin/auditoria.sh
admcom10@com10-g08:~$ sudo tail -n 30 /var/log/auditoria.log
========================================
AUDITORIA DE SEGURIDAD
Fecha: jue 10 dic 2026 19:00:38 -05
Servidor: com10-g08
========================================
1. Archivos con escritura para otros:
0
2. Directorios con escritura para otros sin sticky:
0
3. Cuentas adicionales con UID 0:
0
4. Directorios de grupos sin setgid:
0
========================================

========================================
AUDITORIA DE SEGURIDAD
Fecha: jue 10 dic 2026 19:01:44 -05
Servidor: com10-g08
========================================
1. Archivos con escritura para otros:
1
2. Directorios con escritura para otros sin sticky:
0
3. Cuentas adicionales con UID 0:
0
4. Directorios de grupos sin setgid:
0
========================================

admcom10@com10-g08:~$ sudo chmod o-w /srv/datos/auditoria_prueba.txt
admcom10@com10-g08:~$ ls -l /srv/datos/auditoria_prueba.txt
-rw-rw-r-- 1 root root 0 Dec 11 00:01 /srv/datos/auditoria_prueba.txt
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:02:13 -05
admcom10@com10-g08:~$ sudo bash /usr/local/sbin/auditoria.sh
admcom10@com10-g08:~$ sudo tail -n 30 /var/log/auditoria.log
========================================
AUDITORIA DE SEGURIDAD
Fecha: jue 10 dic 2026 19:01:44 -05
Servidor: com10-g08
========================================
1. Archivos con escritura para otros:
1
2. Directorios con escritura para otros sin sticky:
0
3. Cuentas adicionales con UID 0:
0
4. Directorios de grupos sin setgid:
0
========================================

========================================
AUDITORIA DE SEGURIDAD
Fecha: jue 10 dic 2026 19:02:20 -05
Servidor: com10-g08
========================================
1. Archivos con escritura para otros:
0
2. Directorios con escritura para otros sin sticky:
0
3. Cuentas adicionales con UID 0:
0
4. Directorios de grupos sin setgid:
0
```

### E6 · Evidencia de consola
[Archivo de evidencia](evidencias/E6.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:13:19 -05
admcom10@com10-g08:~$ sudo bash /usr/local/sbin/supervision.sh
admcom10@com10-g08:~$ sudo tail -n 35 /var/log/supervision.log
   3349 root       0  0.0 kworker/u9:2-writeback
[6] Unidades fallidas y estado de ssh
0
active
[7] Errores del registro desde el arranque
3
[8] Alerta del volumen de datos (crítico: 80 %)
ALERTA CRITICA: /srv/datos al 86%
===== 2026-12-11 00:13:23 · com10-g08 =====
[1] Carga 1-5-15 min (nproc=2)
0.00 0.00 0.00 1/176 4525
[2] Memoria available
2314 MB
[3] Intercambio usado
0 MB
[4] Uso de los sistemas de archivos
Mounted on    Use%
/              52%
/boot          12%
/boot/efi       2%
/var/log        6%
/srv/datos      1%
/srv/respaldo   1%
[5] Procesos de mayor CPU
    PID USER      NI %CPU COMMAND
   2530 root       0  0.1 kworker/0:0-events
   1208 root       0  0.0 snapd
      1 root       0  0.0 systemd
[6] Unidades fallidas y estado de ssh
0
active
[7] Errores del registro desde el arranque
3
[8] Alerta del volumen de datos (crítico: 80 %)
OK: /srv/datos al 1%
admcom10@com10-g08:~$ sudo journalctl -p err -b --no-pager | tail -n 10
dic 10 22:52:07 com10-g08 kernel: vmwgfx 0000:00:02.0: [drm] *ERROR* vmwgfx seems to be running on an unsupported hypervisor.
dic 10 22:52:07 com10-g08 kernel: vmwgfx 0000:00:02.0: [drm] *ERROR* This configuration is likely broken.
dic 10 22:52:07 com10-g08 kernel: vmwgfx 0000:00:02.0: [drm] *ERROR* Please switch to a supported graphics device to avoid problems.
```

La medición vigente registra 2314 MB disponibles, intercambio 0 MB, datos al 1 %, cero unidades fallidas y SSH activo. Los tres errores corresponden a vmwgfx; el 86 % es una alerta histórica de la Entrega 2.

## 5 · Directivas de grupo para los clientes   C6 · RA3 CE3

| GPO | NODO | RUTA Y CONFIGURACIÓN | VALOR | VÍNCULO (UO) | FILTRADO |
| --- | --- | --- | --- | --- | --- |
| GPO-Estudiantes | Usuario | Plantillas administrativas → Panel de control → Prohibir el acceso al Panel de control y a Configuración de PC. | Habilitada | Estudiantes | Solo estudiantes |
| GPO-Estudiantes | Usuario | Plantillas administrativas → Sistema → Impedir el acceso al símbolo del sistema. | Habilitada | Estudiantes | Excluye docentes y administradores |
| GPO-Docentes | Usuario | Plantillas administrativas → Panel de control → Prohibir el acceso al Panel de control y a Configuración de PC. | Deshabilitada | Docentes | Solo docentes |
| GPO-Seguridad | Equipo | Configuración de Windows → Configuración de seguridad → Directivas locales → Opciones de seguridad → Inicio de sesión interactivo: límite de inactividad del equipo. | 600 segundos | Sala-P2-2 | Equipos de la sala |

Las directivas de grupo se procesan siguiendo el orden LSDOU: Local, Sitio, Dominio y Unidad Organizativa. En condiciones normales, las configuraciones de la unidad organizativa más cercana tienen prioridad cuando existe un conflicto.

Los estudiantes reciben las restricciones de acceso al Panel de control y al símbolo del sistema mediante la GPO vinculada a su unidad organizativa. Los docentes conservan el acceso al Panel de control mediante su propia GPO y no reciben las restricciones exclusivas de estudiantes, debido al vínculo y al filtrado de seguridad.

Todos los equipos de la sala reciben la configuración de bloqueo por inactividad después de 600 segundos. Si la directiva de seguridad se establece como exigida, las unidades organizativas inferiores no podrán sobrescribir sus configuraciones mediante directivas contradictorias.

Este diseño es una propuesta de implementación, debido a que el proyecto utiliza Ubuntu Server y no dispone de un dominio Active Directory implementado.

### E8 · Evidencia de consola
[Archivo de evidencia](evidencias/E8.txt)

```text
C:\Users\aledr>whoami
aledroxx\aledr

C:\Users\aledr>hostname
Aledroxx

C:\Users\aledr>echo %date% %time%
10/12/2026 19:20:21,24

C:\Users\aledr>gpresult /r /scope user

Herramienta de resultados para la Directiva de grupos del
sistema operativo Microsoft (R) Windows (R) v2.0
© Microsoft Corporation. Todos los derechos reservados.

Creado el ‎10/‎12/‎2026 a las 19:20:35

RSOP datos para ALEDROXX\aledr en ALEDROXX : modo de inicio de sesión
----------------------------------------------------------------------

Configuración del sistema operativo: Estación de trabajo independiente
Versión del sistema operativo:       10.0.22000
Nombre de sitio:                   n/a
Perfil móvil:             n/a
Perfil local:                        C:\Users\aledr
¿Conectado a un vínculo de baja velocidad?: No


CONFIGURACIÓN DE USUARIO
-------------------------

    Última vez que se aplicó la Directiva de grupo: 10/12/2026 a las 13:53:21
    Directivas de grupo aplicadas desden/a
    Umbral del vínculo de baja velocidad de las Directivas de grupo:500 kbps
    Nombre de dominio:                   ALEDROXX
    Tipo de dominio:                     <equipo local>

    Objetos de directiva de grupo aplicados
    ----------------------------------------
        n/a

    Los objetos GPO siguientes no se aplicaron porque fueron filtrados
    -------------------------------------------------------------------
        Directiva de grupo local
            Filtrar:  No aplicado (vacío)

    El usuario es parte de los siguientes Grupos de seguridad
    ---------------------------------------------------------
        Nivel obligatorio alto
        Todos
        Cuenta local y miembro del grupo de administradores
        docker-users
        Administradores
        Usuarios
        NT AUTHORITY\INTERACTIVE
        INICIO DE SESIÓN EN LA CONSOLA
        Usuarios autentificados
        Esta compañía
        [correo omitido por privacidad]
        Cuenta local
        LOCAL
        Autenticación de cuentas en la nube

C:\Users\aledr>whoami /groups

INFORMACIÓN DE GRUPO
--------------------

Nombre de grupo                                                  Tipo           SID                                                                                                         Atributos                                           
================================================================ ============== =========================================================================================================== ========================================================================
Etiqueta obligatoria\Nivel obligatorio medio                     Etiqueta       S-1-16-8192                                                                                                                                                     
Todos                                                            Grupo conocido S-1-1-0                                                                                                     Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
NT AUTHORITY\Cuenta local y miembro del grupo de administradores Grupo conocido S-1-5-114                                                                                                   Grupo usado solo para denegar                       
Aledroxx\docker-users                                            Alias          [SID omitido por privacidad]                                                               Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
BUILTIN\Administradores                                          Alias          S-1-5-32-544                                                                                                Grupo usado solo para denegar                       
BUILTIN\Usuarios                                                 Alias          S-1-5-32-545                                                                                                Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
NT AUTHORITY\INTERACTIVE                                         Grupo conocido S-1-5-4                                                                                                     Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
INICIO DE SESIÓN EN LA CONSOLA                                   Grupo conocido S-1-2-1                                                                                                     Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
NT AUTHORITY\Usuarios autentificados                             Grupo conocido S-1-5-11                                                                                                    Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
NT AUTHORITY\Esta compañía                                       Grupo conocido S-1-5-15                                                                                                    Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
MicrosoftAccount\[correo omitido por privacidad]
[SID omitido por privacidad] manera predeterminada, Grupo habilitado
NT AUTHORITY\Cuenta local                                        Grupo conocido S-1-5-113                                                                                                   Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
LOCAL                                                            Grupo conocido S-1-2-0                                                                                                     Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado
NT AUTHORITY\Autenticación de cuentas en la nube                 Grupo conocido S-1-5-64-36                                                                                                 Grupo obligatorio, Habilitado de manera predeterminada, Grupo habilitado

C:\Users\aledr>net accounts
Tiempo antes del cierre forzado:                  Nunca
Duración mín. de contraseña (días):               0
Duración máx. de contraseña (días):               42
Longitud mínima de contraseña:                    0
Duración del historial de contraseñas:            Ninguna
Umbral de bloqueo:                                Nunca
Duración de bloqueo (minutos):                    30
Ventana de obs. de bloqueo (minutos):             30
Rol del servidor:                                 ESTACION DE TRABAJO
Se ha completado el comando correctamente.
```

La verificación se realizó desde un equipo Windows propio denominado ALEDROXX, configurado como estación de trabajo independiente y sin pertenencia a un dominio Active Directory.

El comando gpresult permitió comprobar que no existen GPO de dominio aplicadas y que la directiva local no se aplica por estar vacía. Mediante whoami /groups se identificó la pertenencia a los grupos locales de seguridad, mientras que net accounts mostró una vigencia máxima de contraseña de 42 días, una longitud mínima de cero caracteres y ausencia de bloqueo por intentos fallidos.

Estos resultados evidencian la importancia de implementar directivas centralizadas de seguridad para los equipos de la sala P2-2. Las GPO planteadas corresponden a un diseño propuesto y no a políticas implementadas en el equipo utilizado para la verificación.

## 6 · Respaldo y restauración   C7 · RA1 CE4 · RA3 CE1

| QUÉ SE COPIA | DESTINO | FRECUENCIA | RETENCIÓN | RESPONSABLE |
| --- | --- | --- | --- | --- |
| /srv/datos | /srv/respaldo · vg_resp/lv-resp | Semanal, domingos a las 02:00 a. m. de Colombia | 4 copias | Daniel Henriquez Navas (admcom10). Ejecución automática mediante root. |

### Script respaldo
[Archivo Bash](scripts/respaldo.sh)

```bash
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
```

### E7 · Evidencia de consola
[Archivo de evidencia](evidencias/E7.txt)

```text
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:30:30 -05
admcom10@com10-g08:~$ sudo bash /usr/local/sbin/respaldo.sh
Copia creada: /srv/respaldo/respaldo_20261210_193035.tar.gz
admcom10@com10-g08:~$ sudo ls -lh /srv/respaldo
total 24K
drwx------ 2 root root 16K Oct 16 21:07 lost+found
-rw------- 1 root root 5.1K Dec 11 00:30 respaldo_20261210_193035.tar.gz
admcom10@com10-g08:~$ sudo tail -n 15 /var/log/respaldo.log
===== jue 10 dic 2026 19:30:35 -05 =====
Servidor: com10-g08
Copia creada: /srv/respaldo/respaldo_20261210_193035.tar.gz
Respaldo completado correctamente
admcom10@com10-g08:~$ sudo mkdir -p /tmp/restaurar
admcom10@com10-g08:~$ sudo chmod 700 /tmp/restaurar
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:32:30 -05
admcom10@com10-g08:~$ sudo tar --acls --xattrs --numeric-owner -xzpf /srv/respaldo/respaldo_20261210_193035.tar.gz -C /tmp/restaurar
admcom10@com10-g08:~$ echo "Código de salida: $?"
Código de salida: 0
admcom10@com10-g08:~$ sudo ls -l /tmp/restaurar/srv/datos/grupos/g01/
total 4
-rw-rw----+ 1 est.perez g01 5 Dec 10 23:25 informe.txt
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:33:17 -05
admcom10@com10-g08:~$ sudo diff -r /srv/datos /tmp/restaurar/srv/datos
admcom10@com10-g08:~$ echo "Código de salida: $?"
Código de salida: 0
admcom10@com10-g08:~$ sudo getfacl -p /srv/datos/grupos/g01
# file: /srv/datos/grupos/g01
# owner: admcom10
# group: g01
# flags: -s-
user::rwx
# group::rwx
# group:docentes:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:docentes:r-x
default:mask::rwx
default:other::---
admcom10@com10-g08:~$ sudo getfacl -p /tmp/restaurar/srv/datos/grupos/g01
# file: /tmp/restaurar/srv/datos/grupos/g01
# owner: admcom10
# group: g01
# flags: -s-
user::rwx
# group::rwx
# group:docentes:r-x
mask::rwx
other::---
default:user::rwx
default:group::rwx
default:group:docentes:r-x
default:mask::rwx
default:other::---
admcom10@com10-g08:~$ sudo getfacl -p /srv/datos/grupos/g01/informe.txt
# file: /srv/datos/grupos/g01/informe.txt
# owner: est.perez
# group: g01
user::rw-
# group::rwx #effective:rw-
# group:docentes:r-x #effective:r--
mask::rw-
other::---
admcom10@com10-g08:~$ sudo getfacl -p /tmp/restaurar/srv/datos/grupos/g01/informe.txt
# file: /tmp/restaurar/srv/datos/grupos/g01/informe.txt
# owner: est.perez
# group: g01
user::rw-
# group::rwx #effective:rw-
# group:docentes:r-x #effective:r--
mask::rw-
other::---
admcom10@com10-g08:~$ sudo bash -c 'diff -u <(getfacl -c /srv/datos/grupos/g01) <(getfacl -c /tmp/restaurar/srv/datos/grupos/g01)'
getfacl: Removing leading '/' from absolute path names
getfacl: Removing leading '/' from absolute path names
admcom10@com10-g08:~$ echo "Código de salida: $?"
Código de salida: 0
admcom10@com10-g08:~$ whoami; hostname; TZ=America/Bogota date
admcom10
com10-g08
jue 10 dic 2026 19:40:03 -05
admcom10@com10-g08:~$ sudo crontab -l
0 7 * * 0 /usr/local/sbin/respaldo.sh >> /var/log/respaldo-cron.log 2>&1
admcom10@com10-g08:~$ sudo systemctl is-active cron
active
```

La restauración y la comparación de contenido y ACL comprobadas finalizaron con código 0. Cron está activo y configurado para los domingos a las 02:00 de Colombia. La primera ejecución automática y la rotación efectiva de cuatro copias aún no se han observado.

## 7 · Evidencia en línea y aporte   C8 · RA3 CE1

Daniel Henriquez Navas (AledroxX97): todas las secciones (0–9), configuración, scripts y evidencias. [Historial de commits](https://github.com/AledroxX97/com10-g08/commits/main/). La captura de publicación se incorpora al PDF tras activar Pages.

## 8 · Verificaciones de aceptación   resumen de V1 a V10

| VER. | RESULTADO ESPERADO | RESULTADO OBTENIDO | CUMPLE |
| --- | --- | --- | --- |
| V1 | touch: cannot touch '…/prueba.txt': Permission denied | El usuario est.gomez no pudo crear un archivo en g02. Permission denied. Código de salida 1. | Sí |
| V2 | -rw-rw----+ con el grupo del área. Con umask 0022 el previsto sin ACL sería 644: si sale 644, la ACL por defecto no rige |  | Sí |
| V3 | Muestra «dato»; la escritura responde Permission denied | El docente doc.lopez pudo leer el contenido «dato», pero la escritura fue denegada. | Sí |
| V4 | rm: cannot remove '…/aviso.txt': Operation not permitted (modo drwxrwxrwt) | El usuario est.gomez no pudo eliminar el archivo aviso.txt de est.perez. Operation not permitted. Directorio con modo 1777. | Sí |
| V5 | User &lt;cuenta> is not allowed to run sudo on com10-g08. | Los usuarios est.perez, est.gomez y doc.lopez no están autorizados para ejecutar sudo. | Sí |
| V6 | permitrootlogin no (el valor por defecto de Ubuntu 24.04 es without-password) | La configuración efectiva de SSH muestra permitrootlogin no. El servicio permanece activo. | Sí |
| V7 | Maximum number of days between password change: el valor del plan (90, propuesto) | Se verificó una vigencia máxima de contraseña de 90 días para las cuatro cuentas de usuarios. | Sí |
| V8 | Detectar al menos un hallazgo antes de corregir y obtener las cuatro consultas en 0 después de la corrección. | Se detectó un archivo con permiso de escritura para otros (modo 666). Se corrigió mediante chmod o-w, quedando en modo 664. La auditoría final devolvió 0 en las cuatro consultas. | Si |
| V9 | diff sin diferencias y getfacl con las entradas de grupo restauradas. | Código de salida 0 en la comparación de archivos y ACL. Se conservaron los permisos, propietarios, grupos y ACL comprobados. | Sí |
| V10 | Identificar las GPO, el tipo de dominio y las políticas de cuentas de un cliente Windows. | Equipo local, GPO no aplicadas (N/A) y políticas locales identificadas. | Si |

## 9 · Limitaciones y fuentes

Durante el desarrollo del proyecto se implementaron y verificaron los controles de seguridad, permisos, auditoría, supervisión y respaldo del servidor. Como limitación, las GPO se diseñaron, pero no se aplicaron en un dominio real debido a la ausencia de Active Directory. Se utilizaron cuentas de estudiantes representativas para las pruebas y queda pendiente observar la primera ejecución automática del respaldo semanal. Asimismo, falta confirmar la correspondencia de las consultas de auditoría con la sesión S10. Como siguiente paso, se propone validar las directivas en un dominio de pruebas y comprobar periódicamente los respaldos. Fuentes oficiales consultadas o por validar antes de la entrega:

Ubuntu Server — OpenSSH: https://documentation.ubuntu.com/server/how-to/security/openssh-server/

Microsoft Learn — gpresult: https://learn.microsoft.com/windows-server/administration/windows-commands/gpresult

Ubuntu manpages (getfacl, setfacl, chage, tar): https://manpages.ubuntu.com/

Canonical — Observabilidad (fuente de Entrega 2): https://documentation.ubuntu.com/server/how-to/observability/

Fuentes internas: COM10 Entrega 1 Grupo 08, secciones 0, 3–5; Entrega 2 Grupo 08, secciones 0, 3–6.
