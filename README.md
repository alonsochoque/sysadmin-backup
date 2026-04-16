# Sistema de Backup Automatizado en Bash
**Curso:** Shell Scripting
**Integrante:** Alonso Choque - Bryan Antezana
**Fecha:** Abril 2026

## Descripción
Scripts en Bash que automatizan copias de seguridad diarias,
verificación de integridad y programación con cron.

## Scripts

### 1. backup.sh
Comprime el directorio origen y guarda el backup en destino.
**Uso:**
bash scripts/backup.sh

### 2. verificar_backup.sh
Verifica el ultimo backup creado y genera un reporte detallado.
**Uso:**
bash scripts/verificar_backup.sh

### 3. programar_backup.sh
Limpia backups antiguos, resume el log con awk, aplica sed
y programa la tarea automatica con cron.
**Uso:**
bash scripts/programar_backup.sh

