#!/bin/bash
# SCRIPT 3: PROGRAMACION Y REPORTE FINAL
# Descripcion: Programa el backup automatico con cron, limpia backups
#              antiguos y genera reporte final consolidado
# Uso: bash programar_backup.sh

# ── Variables ──────────────────────────────────────────
SCRIPTS_DIR=~/backup_system/scripts
DESTINO=~/backup_system/destino
REPORTE_FINAL=~/backup_system/reportes/reporte_final.txt
LOG=~/backup_system/logs/backup.log
DIAS_RETENTION=7
FECHA=$(date +"%Y-%m-%d %H:%M:%S")
USUARIO=$(whoami)

# ── Validacion 1: existen los scripts anteriores ───────
echo "Verificando scripts del sistema..."

for SCRIPT in backup.sh verificar_backup.sh; do
    if [ ! -f "$SCRIPTS_DIR/$SCRIPT" ]; then
        echo "ERROR: No se encontro $SCRIPT en $SCRIPTS_DIR"
        exit 1
    else
        echo "OK: $SCRIPT encontrado"
    fi
done

# ── Validacion 2: hay backups disponibles ──────────────
TOTAL_BACKUPS=$(ls "$DESTINO"/*.tar.gz 2>/dev/null | wc -l)

if [ "$TOTAL_BACKUPS" -eq 0 ]; then
    echo "AVISO: No hay backups todavia. Ejecuta primero backup.sh"
else
    echo "Backups existentes: $TOTAL_BACKUPS"
fi

# ── Limpieza de backups antiguos con find ──────────────
echo ""
echo "Limpiando backups con mas de $DIAS_RETENTION dias..."
ELIMINADOS=$(find "$DESTINO" -name "*.tar.gz" -mtime +$DIAS_RETENTION -print)

if [ -z "$ELIMINADOS" ]; then
    echo "No hay backups antiguos para eliminar"
else
    find "$DESTINO" -name "*.tar.gz" -mtime +$DIAS_RETENTION -print >> "$LOG"
    find "$DESTINO" -name "*.tar.gz" -mtime +$DIAS_RETENTION -delete
    echo "Backups antiguos eliminados"
fi

# ── AWK: resumen de eventos del log ────────────────────
echo ""
echo "Resumen del log con awk:"
echo "─────────────────────────"

if [ -f "$LOG" ]; then
    awk '
    /OK/          { ok++ }
    /ERROR/       { err++ }
    /AVISO/       { aviso++ }
    /VERIFICACION/{ verif++ }
    END {
        printf "Backups exitosos  : %d\n", ok+0
        printf "Errores           : %d\n", err+0
        printf "Avisos            : %d\n", aviso+0
        printf "Verificaciones    : %d\n", verif+0
    }' "$LOG"
else
    echo "AVISO: Log no encontrado"
fi

# ── SED: registrar entorno en archivo de config ────────
CONFIG=~/backup_system/reportes/config.txt
echo "entorno=produccion" > "$CONFIG"
echo "sistema=linux" >> "$CONFIG"
echo "estado=activo" >> "$CONFIG"

echo ""
echo "Antes de sed:"
cat "$CONFIG"

sed -i 's/produccion/desarrollo/g' "$CONFIG"
sed -i 's/activo/configurado/g' "$CONFIG"

echo "Despues de sed:"
cat "$CONFIG"

# ── Programar cron ─────────────────────────────────────
echo ""
echo "Programando backup automatico con cron..."
CRON_JOB="0 2 * * * bash $SCRIPTS_DIR/backup.sh"

# Verificar si ya existe para no duplicar
crontab -l 2>/dev/null | grep -q "backup.sh"

if [ $? -eq 0 ]; then
    echo "AVISO: El cron ya estaba programado"
else
    (crontab -l 2>/dev/null; echo "$CRON_JOB") | crontab -
    echo "Cron programado: todos los dias a las 2am"
fi

echo "Verificando cron:"
crontab -l | grep "backup.sh"

# ── Generar reporte final consolidado ──────────────────
echo ""
echo "Generando reporte final..."

{
echo "============================================"
echo "   REPORTE FINAL - SISTEMA DE BACKUP"
echo "============================================"
echo "Fecha          : $FECHA"
echo "Usuario        : $USUARIO"
echo "Equipo         : $(hostname)"
echo "--------------------------------------------"
echo "ESTADO DEL SISTEMA:"
echo "Backups totales: $TOTAL_BACKUPS"
echo "Retencion      : $DIAS_RETENTION dias"
echo "--------------------------------------------"
echo "RESUMEN DEL LOG:"
if [ -f "$LOG" ]; then
    awk '
    /OK/          { ok++ }
    /ERROR/       { err++ }
    /AVISO/       { aviso++ }
    /VERIFICACION/{ verif++ }
    END {
        printf "  Exitosos    : %d\n", ok+0
        printf "  Errores     : %d\n", err+0
        printf "  Avisos      : %d\n", aviso+0
        printf "  Verificados : %d\n", verif+0
    }' "$LOG"
fi
echo "--------------------------------------------"
echo "CRON PROGRAMADO:"
crontab -l | grep "backup.sh"
echo "============================================"
} > "$REPORTE_FINAL"

echo "Reporte final guardado en: $REPORTE_FINAL"
cat "$REPORTE_FINAL"
