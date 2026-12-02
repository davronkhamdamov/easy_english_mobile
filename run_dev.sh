#!/usr/bin/env bash

set -euo pipefail

detect_local_ip() {
  case "$(uname -s)" in
    Darwin)
      ipconfig getifaddr en0 2>/dev/null || ipconfig getifaddr en1 2>/dev/null || true
      ;;
    Linux)
      if command -v ip >/dev/null 2>&1; then
        ip -4 route get 1.1.1.1 2>/dev/null \
          | awk '{for (i = 1; i <= NF; i++) if ($i == "src") {print $(i + 1); exit}}'
      fi
      ;;
  esac
}

API_URL=${API_URL:-}
if [[ -z "$API_URL" ]]; then
  IP=$(detect_local_ip)
  if [[ -z "$IP" ]]; then
    echo "Could not detect local IP. Set API_URL explicitly, for example:"
    echo "  API_URL=http://192.168.1.10:8080 ./run_dev.sh"
    exit 1
  fi
  API_URL="http://${IP}:8080"
fi

# ApiClient appends paths that start with `/`, so avoid producing `//api/...`.
while [[ "$API_URL" == */ ]]; do
  API_URL=${API_URL%/}
done

echo "Using API: $API_URL"
exec flutter run "--dart-define=API_URL=$API_URL" "$@"
