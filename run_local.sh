#!/usr/bin/env bash
# Runs all 5 services with SQLite, no Docker needed. Ctrl+C stops everything.
set -e
trap 'kill $(jobs -p) 2>/dev/null' EXIT
uvicorn services.users.main1:app --port 8001 &
uvicorn services.products.main2:app --port 8002 &
uvicorn services.orders.main3:app --port 8003 &
uvicorn services.payments.main4:app --port 8004 &
uvicorn services.gateway.main5:app --port 8000 &
wait
