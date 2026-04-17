#!/bin/bash
# SCRIPT 1: COPIA DE SEGURIDAD
# Descripcion: Comprime el directorio origen y lo guarda en destino
# Uso: bash backup.sh

# ── Variables ──────────────────────────────────────────
ORIGEN=~/backup_system/origen
DESTINO=~/backup_system/destino
LOG=~/backup_system/logs/backup.log
FECHA=$(date +"%Y-%m-%d_%H-%M-%S")
NOMBRE_BACKUP="backup_$FECHA.tar.gz"
USUARIO=$(whoami)

# ── Validacion 1: existe el directorio origen ──────────
if [ ! -d "$ORIGEN" ]; then
    echo "ERROR: El directorio origen no existe: $ORIGEN"
    echo "$(date) - ERROR: origen no encontrado" >> "$LOG"
    exit 1
fi

# ── Validacion 2: existe el directorio destino ─────────
if [ ! -d "$DESTINO" ]; then
    echo "AVISO: Creando directorio destino..."
    mkdir -p "$DESTINO"
fi

# ── Validacion 3: el origen no esta vacio ──────────────
if [ -z "$(ls -A $ORIGEN)" ]; then
    echo "AVISO: El directorio origen esta vacio. No se genera backup."
    echo "$(date) - AVISO: origen vacio, backup omitido" >> "$LOG"
    exit 0
fi

# ── Crear el backup ────────────────────────────────────
echo "Iniciando backup..."
tar -czf "$DESTINO/$NOMBRE_BACKUP" -C "$ORIGEN" .

# ── Validacion 4: el backup se creo correctamente ──────
if [ $? -eq 0 ]; then
    TAMANO=$(du -sh "$DESTINO/$NOMBRE_BACKUP" | awk '{print $1}')
    echo "Backup creado exitosamente: $NOMBRE_BACKUP ($TAMANO)"
    echo "$(date) - OK: $NOMBRE_BACKUP - Tamaño: $TAMANO - Usuario: $USUARIO" >> "$LOG"
else
    echo "ERROR: Fallo al crear el backup."
    echo "$(date) - ERROR: fallo al crear $NOMBRE_BACKUP" >> "$LOG"
    exit 1
fi
# Revision final completada para la sustentacion
