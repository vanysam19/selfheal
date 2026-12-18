#!/bin/bash
cd "$(dirname "$0")"
URL=http://localhost:8080/health
LOG=incidents.log
MAX=3
fails=0

log(){ echo "$(date '+%F %T') $1" | tee -a "$LOG"; }
ok(){ curl -fs --max-time 2 "$URL" >/dev/null; }

log "watchdog запущен"
while true; do
  if ok; then
    fails=0
  else
    fails=$((fails+1))
    log "WARN: проверка не пройдена ($fails/2)"
    if [ $fails -ge 2 ]; then
      log "INCIDENT: приложение недоступно"
      for i in $(seq 1 $MAX); do
        log "Восстановление: попытка $i/$MAX"
        docker rm -f selfheal-app >/dev/null 2>&1
        ansible-playbook deploy.yml >/dev/null 2>&1
        sleep 3
        if ok; then log "RECOVERED: приложение восстановлено"; break; fi
      done
      if ! ok; then
        log "ALERT: лимит попыток исчерпан, нужен администратор"
        exit 1
      fi
      fails=0
    fi
  fi
  sleep 5
done
