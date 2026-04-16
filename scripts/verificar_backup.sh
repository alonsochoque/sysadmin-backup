#!/bin/bash
# SCRIPT 2: VERIFICACION DE BACKUP
# Descripcion: Verifica el ultimo backup creado, muestra su contenido
#              y genera un reporte detallado
# Uso: bash verificar_backup.sh

# ── Variables ──────────────────────────────────────────
DESTINO=~/backup_system/destino
REPORTE=~/backup_system/reportes/reporte_verificacion.txt
LOG=~/backup_system/logs/backup.log
FECHA=$(date +"%Y-%m-%d %H:%M:%S")

# ── Validacion 1: existe el directorio destino ─────────
if [ ! -d "$DESTINO" ]; then
    echo "ERROR: El directorio destino no existe: $DESTINO"
    exit 1
fi

# ── Validacion 2: hay backups disponibles ──────────────
ULTIMO_BACKUP=$(ls -t "$DESTINO"/*.tar.gz 2>/dev/null | head -1)

if [ -z "$ULTIMO_BACKUP" ]; then
    echo "ERROR: No se encontraron backups en $DESTINO"
    echo "Ejecuta primero backup.sh"
    exit 1
fi

# ── Informacion del backup ─────────────────────────────
NOMBRE=$(basename "$ULTIMO_BACKUP")
TAMANO=$(du -sh "$ULTIMO_BACKUP" | awk '{print $1}')
ARCHIVOS=$(tar -tzf "$ULTIMO_BACKUP" | wc -l)

echo "Ultimo backup encontrado: $NOMBRE"
echo "Tamaño: $TAMANO"
echo "Archivos dentro: $ARCHIVOS"

# ── Mostrar contenido del backup ───────────────────────
echo ""
echo "Contenido del backup:"
echo "─────────────────────"
tar -tzf "$ULTIMO_BACKUP"

# ── Validacion 3: integridad del archivo ───────────────
echo ""
echo "Verificando integridad..."
tar -tzf "$ULTIMO_BACKUP" > /dev/null 2>&1

if [ $? -eq 0 ]; then
    ESTADO="OK - Backup integro"
    echo "Resultado: $ESTADO"
else
    ESTADO="ERROR - Backup corrupto"
    echo "Resultado: $ESTADO"
fi

# ── Generar reporte ────────────────────────────────────
echo "Generando reporte..."

{
echo "=============================="
echo " REPORTE DE VERIFICACION"
echo "=============================="
echo "Fecha        : $FECHA"
echo "Backup       : $NOMBRE"
echo "Tamaño       : $TAMANO"
echo "Archivos     : $ARCHIVOS"
echo "Estado       : $ESTADO"
echo "------------------------------"
echo "Contenido:"
tar -tzf "$ULTIMO_BACKUP"
echo "=============================="
} > "$REPORTE"

echo "Reporte guardado en: $REPORTE"
echo "$(date) - VERIFICACION: $NOMBRE - $ESTADO" >> "$LOG"
