#!/bin/sh
# Copia notturna dell'archivio, lanciata da cron nel servizio mongodb_backup.
# Le copie oltre i giorni di conservazione si cancellano solo dopo una copia riuscita.
HOST="${MONGO_HOST:-mongodb_1}"
DEST="${BACKUP_DIR:-/backup}"
GIORNI="${BACKUP_GIORNI:-30}"
oggi=$(date +%Y-%m-%d)
parziale="$DEST/.in-corso"

rm -rf "$parziale"
if ! mongodump --host "$HOST" --out "$parziale"; then
  rm -rf "$parziale"
  echo "backup $oggi: FALLITO, nessuna copia vecchia cancellata" >&2
  exit 1
fi
if [ ! -d "$parziale" ]; then
  echo "backup $oggi: FALLITO, l'archivio risulta vuoto, nessuna copia vecchia cancellata" >&2
  exit 1
fi
rm -rf "${DEST:?}/$oggi"
mv "$parziale" "$DEST/$oggi" || exit 1
echo "backup $oggi: riuscito"

limite=$(date -d "@$(($(date +%s) - GIORNI * 86400))" +%Y%m%d)
# Solo cartelle con una data come nome: il resto non si tocca.
for copia in "$DEST"/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]; do
  [ -d "$copia" ] || continue
  giorno=$(basename "$copia" | tr -d -)
  if [ "$giorno" -lt "$limite" ]; then
    rm -rf "$copia" && echo "cancellata la copia $(basename "$copia")"
  fi
done
