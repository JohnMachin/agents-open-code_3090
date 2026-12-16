#!/usr/bin/env bash
# Health-check de production : à lancer par cron ou un timer systemd (toutes les 5 minutes).
# Vérifie les services docker compose du projet et les endpoints HTTP de $ENDPOINTS,
# écrit prod/STATUS.json et crée un rapport dans prod/incidents/ à chaque défaillance.
# Exemple cron : */5 * * * * cd /chemin/du/projet && ENDPOINTS="http://localhost:8080/health" ./monitoring/check.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROD="$ROOT/prod"
mkdir -p "$PROD/incidents"
ENDPOINTS="${ENDPOINTS:-}"
TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
failures=""

if command -v docker >/dev/null 2>&1 && [ -f "$ROOT/docker-compose.yml" ]; then
  while read -r line; do
    [ -z "$line" ] && continue
    name="$(echo "$line" | awk '{print $1}')"
    state="$(echo "$line" | awk '{print $3}')"
    case "$state" in
      Up|Up (healthy)) ;;
      *) failures+="$name ($state)
" ;;
    esac
  done < <(docker compose -f "$ROOT/docker-compose.yml" ps 2>/dev/null | tail -n +2)
fi

for url in $ENDPOINTS; do
  code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$url" || echo 000)"
  [ "$code" = "200" ] || failures+="$url (HTTP $code)
"
done

if [ -n "$failures" ]; then
  printf '{
  "checked_at": "%s",
  "status": "INCIDENT",
  "failures": %s
}
' "$TS" "$(printf '%b' "$failures" | sed 's/"/\\"/g' | awk 'BEGIN{ORS="";first=1} NF{if(!first)printf ", ";first=0;printf "\"%s\"", $0}')" > "$PROD/STATUS.json"
  printf '## Incident %s

### Défaillances
%b
' "$TS" "$failures" > "$PROD/incidents/$(date -u +%Y%m%dT%H%M%SZ).md"
  exit 1
fi

printf '{
  "checked_at": "%s",
  "status": "OK",
  "failures": []
}
' "$TS" > "$PROD/STATUS.json"
exit 0
