#!/bin/bash

IP=$(ipconfig getifaddr en0)

if [ -z "$IP" ]; then
  IP=$(ipconfig getifaddr en1)
fi

if [ -z "$IP" ]; then
  echo "Could not detect local IP"
  exit 1
fi

echo "Using API: http://$IP:8080"

flutter run --dart-define=API_URL=http://$IP:8080
