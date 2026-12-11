#!/usr/bin/env bash
# Ambiente di prova di Targhe System. Uso: ./prova.sh <comando>, vedi README.md.
set -euo pipefail
cd "$(dirname "$0")"
# Due copie possono girare insieme: PROVA=b BIND_IP=127.0.0.2 ./prova.sh su
export BIND_IP="${BIND_IP:-127.0.0.1}"
PROGETTO="targhe-prova-${PROVA:-a}"
dc() { docker compose -p "$PROGETTO" -f compose.yaml "$@"; }
mongo() { dc exec -T mongodb mongo --quiet targheTools --eval "$1"; }

case "${1:-}" in
  su)
    dc up -d --build "${@:2}"
    echo "Caricamento: http://$BIND_IP:8080  Visualizzatore: http://$BIND_IP:8082  API: http://$BIND_IP:5678" ;;
  giu)
    dc down -v --remove-orphans --rmi local ;;
  vuota)
    mongo 'db.datiPassaggiTarghe.remove({}); if (db.caricamenti) db.caricamenti.remove({})' ;;
  riempi)
    mongo "var b=[],n=${2:-25000},v=[81,2570,54,2572,2578,2726,2734,2733,2732],a=['111','916','913','111-916'];
      for(var i=0;i<n;i++){b.push({carPlate:'YY'+(1000000+i),timeStamp:new Date(Date.UTC(2023,0,1)+i*3600000).toISOString().slice(0,19),cameraName:'TARGHA 19',reason:'Revisione scaduta',reasonCode:i%4?'LAPSED_REVISION':'LAPSED_POLICY',country:'ITA',cameraID:'PROVA',count:'',streetCode:v[i%9],officerID:a[i%4]});
      if(b.length==1000){db.datiPassaggiTarghe.insertMany(b);b=[]}} if(b.length)db.datiPassaggiTarghe.insertMany(b); print(db.datiPassaggiTarghe.count())" ;;
  mongo) mongo "$2" ;;
  dc) dc "${@:2}" ;;
  *) echo "Uso: $0 su|giu|vuota|riempi [n]|mongo '<js>'|dc <argomenti di docker compose>" >&2; exit 2 ;;
esac
