#!/usr/bin/env bash
set -euo pipefail

PORT=8000
ROOT="$(pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Errore: python3 non trovato."
  exit 1
fi

get_ip() {
  local ip
  ip="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')"
  if [[ -z "${ip:-}" ]]; then
    ip="$(hostname -I 2>/dev/null | awk '{print $1}')"
  fi
  printf '%s' "${ip:-127.0.0.1}"
}

printf 'Modalità di avvio:\n'
printf '  1) Solo localhost\n'
printf '  2) Rete locale\n'
read -rp 'seleziona: ' choice

case "${choice:-1}" in
  1)
    echo
    echo "Standby Web disponibile su: http://localhost:${PORT}"
    echo "Premi Ctrl+C per fermare il server."
    python3 -m http.server "${PORT}" --bind 127.0.0.1 --directory "$ROOT"
    ;;
  2)
    IP="$(get_ip)"
    echo
    echo "Standby Web disponibile su:"
    echo "  PC:      http://localhost:${PORT}"
    echo "  Rete:    http://${IP}:${PORT}"
    echo
    echo "Premi Ctrl+C per fermare il server."

    python3 - "$ROOT" "$PORT" <<'PY'
import json
import os
import sys
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path

root = Path(sys.argv[1]).resolve()
port = int(sys.argv[2])


def read_host_battery():
    base = Path('/sys/class/power_supply')
    batteries = sorted(base.glob('BAT*/capacity'))
    if not batteries:
        return None
    try:
        values = []
        charging = False
        for cap in batteries:
            values.append(float(cap.read_text().strip()))
            status = cap.parent / 'status'
            if status.exists() and status.read_text().strip().lower() in {'charging', 'full'}:
                charging = True
        if not values:
            return None
        return {
            'level': max(0, min(100, round(sum(values) / len(values), 1))),
            'charging': charging,
            'source': 'host'
        }
    except (OSError, ValueError):
        return None


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(root), **kwargs)

    def do_GET(self):
        if self.path.split('?', 1)[0] == '/__standby_battery':
            data = read_host_battery()
            if data is None:
                self.send_response(204)
                self.end_headers()
                return
            payload = json.dumps(data).encode()
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_header('Cache-Control', 'no-store, no-cache, must-revalidate')
            self.send_header('Content-Length', str(len(payload)))
            self.end_headers()
            self.wfile.write(payload)
            return
        super().do_GET()

    def log_message(self, fmt, *args):
        print('%s - %s' % (self.address_string(), fmt % args))


server = ThreadingHTTPServer(('0.0.0.0', port), Handler)
try:
    server.serve_forever()
except KeyboardInterrupt:
    pass
finally:
    server.server_close()
PY
    ;;
  *)
    echo "Scelta non valida."
    exit 1
    ;;
esac
